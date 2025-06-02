import express from "express";
import cors from "cors";
import mysql from "mysql2";
import bodyParser from "body-parser";
import multer from "multer";
import path from "path";

const app = express();
const corsOptions = {
  origin: "*",
  credentials: true,
  optionSuccessStatus: 200,
};
app.use(cors(corsOptions));
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: false }));

const PORT = 3001;

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, "../LAPTOPS/client/src/assets/products");
  },
  filename: (req, file, cb) => {
    cb(
      null,
      file.fieldname +
        "_" +
        (Date.now() + Math.round(Math.random() * 1e7)) +
        path.extname(file.originalname)
    );
  },
});

const upload = multer({
  storage,
  limits: { fileSize: 1024 * 1024 },
});

const connection = mysql.createConnection({
  host: "localhost",
  user: "root",
  password: "DjarmyProduction619###",
  database: "laptopsecommerce",
  keepAliveInitialDelay: 10000,
  enableKeepAlive: true,
});

app.post("/upload", upload.single("product-image"), (req, res) => {
  // handle product images uploaded and add it to the database
  const imageName = req.file.filename;
  const {
    prod_name,
    price,
    description,
    category_id,
    newCategory,
    dimensions,
    weight,
    stock,
    sale_price,
  } = req.body;
  if (category_id === "add-new") {
    connection.query(
      `INSERT INTO categories (name) VALUES ('${newCategory}')`,
      (err, results, fields) => {
        if (err) {
          console.log(err);
          res.status(500).send("Server error");
          return;
        }
        const newCategoryId = results.insertId;
        connection.query(
          `
          INSERT INTO products 
          (prod_name, description, price, image_url, category_id, dimensions, weight, stock, sale_price) 
          VALUES ('${prod_name}', '${description}', '${price}', '/src/assets/products/${imageName}', '${newCategoryId}', '${dimensions}', '${weight}', '${stock}', ${
            sale_price ? `'${sale_price}'` : "NULL"
          })`,
          (err, results, fields) => {
            if (err) {
              console.log(err);
              res.status(500).send("Server error");
              return;
            }
            res.status(200).send("Product added successfully");
          }
        );
      }
    );
  } else {
    connection.query(
      `INSERT INTO products (prod_name, description, price, image_url, category_id, dimensions, weight, stock, sale_price) VALUES ('${prod_name}', '${description}', '${price}', '/src/assets/products/${imageName}', '${category_id}', '${dimensions}', '${weight}', '${stock}', ${
        sale_price ? `'${sale_price}'` : "NULL"
      })`,
      (err, results, fields) => {
        if (err) {
          console.log(err);
          res.status(500).send("Server error");
          return;
        }
        res.status(200).send("Product added successfully");
      }
    );
  }
  console.log(req.body);
});

app.post("/signin", (req, res) => {
  let sql;
  if (req.body) {
    const user = req.body;
    sql = `INSERT INTO users(first_name, last_name, email, password, role)
    VALUES('${user.firstName}', '${user.lastName}', '${user.email}', '${user.password}', 'customer')`;
    connection.query(sql, (err, results, fields) => {
      if (err) {
        console.log(err);
        res.status(500);
      } else res.status(200).json({ id: results.insertId });
    });
  } else res.status(500);
  console.log(req.body);
});

app.post("/login", (req, res) => {
  let sql;
  if (req.body) {
    const user = req.body;
    sql = `SELECT * FROM users WHERE email = '${user.email}' AND password = '${user.password}'`;
    connection.query(sql, (err, results, fields) => {
      console.log(results);
      if (err) {
        console.log(err);
        res.status(500);
      } else {
        if (results.length > 0) {
          res.status(200).json({
            id: results[0].user_id,
            isAdmin: results[0].role === "admin",
          });
        } else {
          res.status(401).json({ message: "Invalid email or password" });
        }
      }
    });
  } else res.status(500);
});

app.get("/user/:userId", (req, res) => {
  const userId = req.params.userId;
  let sql = `SELECT * FROM users WHERE user_id = ${userId}`;
  connection.query(sql, (err, result, fields) => {
    if (err) console.log(err);
    res.status(200).json(result[0]);
  });
});

// DELETE all cart items for a user (clear cart)
// DELETE a single cart item remains the same:




app.get("/users", (req, res) => {
  let sql = `
  SELECT email, password, first_name, last_name, SUM(order_total) as total_purchased 
  FROM users 
  LEFT JOIN orders
  ON orders.customer_id = users.user_id
  WHERE role = 'customer'
  GROUP BY user_id
  `;
  connection.query(sql, (err, results) => {
    if (err) console.log(err);
    res.status(200).json(results);
  });
});




app.get("/cart/:userId", (req, res) => {
  const userId = req.params.userId;
  const sql = `SELECT * FROM cart_item_total_and_discount WHERE customer_id = ${userId}`;
  const sql2 = `SELECT SUM(total_price) AS all_total_price FROM cart_item_total_and_discount WHERE customer_id = ${userId}`;

  connection.query(sql, (err, result) => {
    if (err) {
      console.error("Error in first query:", err);
      return res.status(500).send("Server error");
    }
    const firstResult = result;
    connection.query(sql2, (err, result2) => {
      if (err) {
        console.error("Error in second query:", err);
        return res.status(500).send("Server error");
      }
      // Safely get the total price; if no rows returned, default to 0
      const allTotalPrice =
        result2 && result2.length > 0 && result2[0].all_total_price != null
          ? result2[0].all_total_price
          : 0;
      return res.status(200).json({
        items: firstResult,
        allTotalPrice: allTotalPrice,
      });
    });
  });
});


app.post("/cart/:userId", (req, res) => {
  const userId = req.params.userId;
  const { productId, quantity } = req.body;

  // First, check if the product already exists in the cart for the user
  connection.query(
    "SELECT * FROM carts WHERE customer_id = ? AND product_id = ?",
    [userId, productId],
    (error, results) => {
      if (error) {
        res.status(500).send("Server error");
      } else if (results.length > 0) {
        // If the product already exists in the cart, update the quantity
        const newQuantity = +results[0].quantity + +quantity;
        connection.query(
          "UPDATE carts SET quantity = ? WHERE customer_id = ? AND product_id = ?",
          [newQuantity, userId, productId],
          (error, results) => {
            if (error) {
              res.status(500).send("Server error");
            } else {
              res.send("Cart updated successfully");
            }
          }
        );
      } else {
        // If the product doesn't exist in the cart, create a new cart item
        connection.query(
          "INSERT INTO carts (customer_id, product_id, quantity) VALUES (?, ?, ?)",
          [userId, productId, quantity],
          (error, results) => {
            if (error) {
              res.status(500).send("Server error");
            } else {
              res.send("Cart item added successfully");
            }
          }
        );
      }
    }
  );
});



app.delete("/cart/:userId", (req, res) => {
  const userId = req.params.userId;
  connection.query(
    "DELETE FROM carts WHERE customer_id = ?",
    [userId],
    (error, results) => {
      if (error) {
        console.log(error);
        res.status(500).send("Server error");
        return;
      } else {
        res.status(200).send("Cart deleted successfully");
      }
    }
  );
});

app.get("/cart/:userId", (req, res) => {
  const userId = req.params.userId;
  const sql = `SELECT * FROM cart_item_total_and_discount WHERE customer_id = ${userId}`;
  const sql2 = `SELECT SUM(total_price) AS all_total_price FROM cart_item_total_and_discount WHERE customer_id = ${userId}`;

  connection.query(sql, (err, result) => {
    if (err) {
      console.error("Error in first query:", err);
      return res.status(500).send("Server error in fetching cart items");
    }
    const firstResult = result;
    connection.query(sql2, (err, result2) => {
      if (err) {
        console.error("Error in second query:", err);
        return res.status(500).send("Server error in calculating total price");
      }
      const allTotalPrice =
        result2 && result2.length > 0 && result2[0].all_total_price != null
          ? result2[0].all_total_price
          : 0;
      return res.status(200).json({
        items: firstResult,
        allTotalPrice: allTotalPrice,
      });
    });
  });
});

// 1. Create Order (remains the same)
app.post("/checkout/:userId", (req, res) => {
  const userId = req.params.userId;
  const { address, orderTotal, paymentMethod } = req.body;
  connection.query(
    "INSERT INTO orders (customer_id, shipping_address, order_total, payment_method) VALUES (?, ?, ?, ?)",
    [userId, address, orderTotal, paymentMethod],
    (error, results) => {
      if (error) {
        console.log(error);
        return res.status(500).send("Server error");
      }
      res.status(200).json({ order_id: results.insertId });
    }
  );
});
/*
// 2. Process Order Details and Clear Cart
// 2. Process Order Details and Clear Cart
app.post("/checkout/:userId/:orderId", (req, res) => {
  const orderId = req.params.orderId;
  const userId = req.params.userId;
  const { cartItems } = req.body;
  
  // Build an array of promises for each cart item
  const queries = cartItems.map(item => {
    return new Promise((resolve, reject) => {
      connection.query(
        "INSERT INTO orderdetails (order_id, product_id, quantity, unit_price, discount) VALUES (?, ?, ?, ?, ?)",
        [orderId, item.product_id, item.quantity, item.price, item.discount],
        (err, results) => {
          if (err) {
            console.log("Error inserting orderdetails:", err);
            return reject(err);
          }
          // Update product stock
          const sql = `UPDATE products SET stock = stock - ${item.quantity} WHERE product_id = ${item.product_id}`;
          connection.query(sql, (err, result) => {
            if (err) {
              console.log("Error updating product stock:", err);
              return reject(err);
            }
            resolve();
          });
        }
      );
    });
  });
  
  Promise.all(queries)
    .then(() => {
      // After processing all order details, clear the cart for this user.
      connection.query(
        "DELETE FROM carts WHERE customer_id = ?",
        [userId],
        (err, results) => {
          if (err) {
            console.error("Error deleting cart items:", err);
            return res.status(500).send("Server error on cart deletion");
          }
          res.status(200).send("Checkout processed successfully, cart cleared");
        }
      );
    })
    .catch(err => {
      console.error("Checkout error:", err);
      res.status(500).send("Server error during checkout");
    });
});*/
app.post("/checkout/:userId/:orderId", (req, res) => {
  const orderId = req.params.orderId;
  const userId = req.params.userId;
  const { cartItems } = req.body;

  // Validate that cartItems is an array and not empty.
  if (!Array.isArray(cartItems) || cartItems.length === 0) {
    return res.status(400).send("Cart is empty.");
  }

  // Process each cart item by inserting it into orderdetails.
  const promises = cartItems.map(item => {
    return new Promise((resolve, reject) => {
      connection.query(
        "INSERT INTO orderdetails (order_id, product_id, quantity, unit_price, discount) VALUES (?, ?, ?, ?, ?)",
        [orderId, item.product_id, item.quantity, item.price, item.discount],
        (err, results) => {
          if (err) {
            console.error("Error inserting orderdetails:", err);
            return reject(err);
          }
          // Note: The trigger will automatically update the product stock.
          resolve();
        }
      );
    });
  });

  // Once all order details are inserted, clear the cart for this user.
  Promise.all(promises)
    .then(() => {
      connection.query(
        "DELETE FROM carts WHERE customer_id = ?",
        [userId],
        (err, results) => {
          if (err) {
            console.error("Error clearing cart:", err);
            return res.status(500).send("Error clearing cart.");
          }
          return res.status(200).send("Checkout processed successfully, cart cleared");
        }
      );
    })
    .catch(err => {
      console.error("Checkout error:", err);
      return res.status(500).send("Server error during checkout");
    });
});


let categories,
  checkedCategories = [];
let filteredCategories = [];

app.post("/checked-categories", (req, res) => {
  checkedCategories = req.body;
  res.status(200).send("Sent Successfully");
});


// Endpoint to get average ratings from the products table
app.get("/average-ratings/", (req, res) => {
  const sql = `SELECT product_id, average_rating FROM products WHERE is_deleted = 0`;
  connection.query(sql, (err, results) => {
    if (err) {
      console.error("Error fetching average ratings:", err);
      return res.status(500).send("Server error");
    }
    // Build an object with product_id as key and average_rating as value
    const avgRatings = results.reduce((acc, curr) => {
      acc[curr.product_id] = curr.average_rating;
      return acc;
    }, {});
    res.status(200).json(avgRatings);
  });
});

// Updated /products endpoint that now includes the average_rating column
/*
app.get("/products", (req, res) => {
  let whereString = "";
  let searchString = "";
  const filterPrice = req.query.price === "highest" ? "DESC" : "ASC";

  // Fetch categories (used for filtering)
  connection.query(`SELECT * FROM categories`, (err, results) => {
    if (err) throw err;
    categories = results;
  });

  const search = req.query.search ?? "";
  if (checkedCategories.length && categories)
    filteredCategories = categories.filter((_, i) => checkedCategories[i]);
  if (filteredCategories.length > 0) {
    filteredCategories.forEach((category, i, catArr) => {
      whereString += `categories.category_id = ${category.category_id}`;
      if (i < catArr.length - 1) whereString += " OR ";
    });
  }
  if (search) {
    searchString += `AND prod_name LIKE '%${search}%'`;
  }
  
  // Build SQL query to select products along with their category name and average_rating
  let sql = `SELECT products.*, categories.name as category_name, products.average_rating
             FROM products 
             INNER JOIN categories 
             ON products.category_id = categories.category_id
             WHERE is_deleted = 0 ${searchString}
             ORDER BY IF(sale_price IS NULL, price, sale_price) ${filterPrice}`;
  
  if (whereString) {
    sql = `SELECT products.*, categories.name as category_name, products.average_rating
           FROM products 
           INNER JOIN categories 
           ON products.category_id = categories.category_id
           WHERE ${whereString} AND is_deleted = 0 ${searchString}
           ORDER BY IF(sale_price IS NULL, price, sale_price) ${filterPrice}`;
  }
  
  connection.query(sql, (err, results) => {
    if (err) throw err;
    res.status(200).json(results);
  });
});

*/
app.get("/products", (req, res) => {
  let whereString = "";
  let searchString = "";
  const filterPrice = req.query.price === "highest" ? "DESC" : "ASC";

  // Fetch categories (used for filtering)
  connection.query(`SELECT * FROM categories`, (err, results) => {
    if (err) throw err;
    categories = results;
  });

  const search = req.query.search ?? "";
  if (checkedCategories.length && categories)
    filteredCategories = categories.filter((_, i) => checkedCategories[i]);
  if (filteredCategories.length > 0) {
    filteredCategories.forEach((category, i, catArr) => {
      whereString += `categories.category_id = ${category.category_id}`;
      if (i < catArr.length - 1) whereString += " OR ";
    });
  }
  if (search) {
    searchString += `AND prod_name LIKE '%${search}%'`;
  }
  
  // Build SQL query using the discount function get_discount_percentage()
  let sql = `
    SELECT products.*,
           categories.name as category_name,
           products.average_rating,
           get_discount_percentage(products.product_id) AS discount_percentage
    FROM products 
    INNER JOIN categories 
      ON products.category_id = categories.category_id
    WHERE is_deleted = 0 ${searchString}
    ORDER BY IF(sale_price IS NULL, price, sale_price) ${filterPrice}
  `;
  
  if (whereString) {
    sql = `
      SELECT products.*,
             categories.name as category_name,
             products.average_rating,
             get_discount_percentage(products.product_id) AS discount_percentage
      FROM products 
      INNER JOIN categories 
        ON products.category_id = categories.category_id
      WHERE ${whereString} AND is_deleted = 0 ${searchString}
      ORDER BY IF(sale_price IS NULL, price, sale_price) ${filterPrice}
    `;
  }
  
  connection.query(sql, (err, results) => {
    if (err) {
      console.error("Error fetching products:", err);
      return res.status(500).send("Server error");
    }
    res.status(200).json(results);
  });
});




app.delete("/products/:productId", (req, res) => {
  const productId = req.params.productId;
  const sql = `CALL DeleteProductCascade(${productId})`;
  connection.query(sql, (err, result, fields) => {
    if (err) {
      console.error("Error in DeleteProductCascade:", err);
      return res.status(500).json({ error: "Server error" });
    }
    return res.status(200).json({ message: "Product removed successfully" });
  });
});


app.get("/categories", async (req, res) => {
  let sql = `SELECT * FROM categories`;
  connection.query(sql, (err, results, fields) => {
    categories = results;
    if (err) {
      res.status(500).send(err.message);
      return;
    }
    res.status(200).json(results);
  });
});

app.get("/products/:productId", (req, res) => {
  const productId = req.params.productId;
  let sql = `SELECT * FROM products WHERE product_id = ${productId}`;
  connection.query(sql, (err, result, fields) => {
    if (err) console.log(err);
    res.status(200).json(result);
  });
});

app.put("/products/:productId", upload.single("product-image"), (req, res) => {
  const imageName = req.file ? req.file.filename : null;
  const productId = req.params.productId;
  const {
    prod_name,
    price,
    description,
    category_id,
    newCategory,
    dimensions,
    weight,
    stock,
    sale_price,
    oldImage,
  } = req.body;
  if (category_id === "new-data") {
    connection.query(
      `INSERT INTO categories (name) VALUES ('${newCategory}')`,
      (err, results, fields) => {
        if (err) {
          console.log(err);
          res.status(500).send("Server error");
          return;
        }
        const newCategoryId = results.insertId;
        let sql = `
        UPDATE products
        SET prod_name = '${prod_name}',
            price = ${price},
            description = '${description}',
            category_id = ${newCategoryId},
            dimensions = '${dimensions}',
            weight = ${weight},
            stock = ${stock},
            sale_price = ${sale_price || "NULL"},
            image_url = '${
              imageName ? `/src/assets/products/${imageName}` : oldImage
            }'
        WHERE product_id = ${productId}
      `;
        connection.query(sql, (err, result, fields) => {
          if (err) throw err;
          res.status(200).json(result);
        });
      }
    );
  } else {
    let sql = `
  UPDATE products
  SET prod_name = '${prod_name}',
      price = ${price},
      description = '${description}',
      category_id = ${category_id},
      dimensions = '${dimensions}',
      weight = ${weight},
      stock = ${stock},
      sale_price = ${sale_price || "NULL"},
      image_url = '${
        imageName ? `/src/assets/products/${imageName}` : oldImage
      }'
  WHERE product_id = ${productId}
`;
    connection.query(sql, (err, result) => {
      if (err) throw err;
      res.status(200).json(result);
    });
  }
});

app.get("/products-top4", (req, res) => {
  const sql = `SELECT * FROM products WHERE is_deleted = 0 ORDER BY product_id DESC LIMIT 4`;
  connection.query(sql, (err, result, fields) => {
    if (err) throw err;
    res.status(200).json(result);
  });
});

app.get("/has-user-purchased-product/:userId/:productId", (req, res) => {
  const userId = req.params.userId;
  const productId = req.params.productId;
  let sql = `CALL HasUserBoughtProduct(${userId}, ${productId}, @hasBought)`;
  connection.query(sql, (err, result, fields) => {
    if (err) throw err;
    connection.query(
      "SELECT @hasBought AS hasBought",
      (err, result, fields) => {
        if (err) throw err;
        res.status(200).json(result[0]);
      }
    );
  });
});

app.post("/review/:userId/:productId", (req, res) => {
  const userId = req.params.userId;
  const productId = req.params.productId;
  const { rating, title, description } = req.body;
  let sql = `INSERT INTO reviews (product_id, customer_id, rating, review_title, review_text) VALUES (?, ?, ?, ?, ?)`;
  connection.query(
    sql,
    [productId, userId, rating, title, description],
    (err, result, fields) => {
      if (err) throw err;
      res.status(200).json(result);
    }
  );
});

app.get("/review/:userId/:productId", (req, res) => {
  const userId = req.params.userId;
  const productId = req.params.productId;
  let sql = `SELECT * FROM reviews WHERE customer_id = ${userId} AND product_id = ${productId}`;
  connection.query(sql, (err, result, fields) => {
    if (err) {
      console.log(err);
      throw err;
    }
    res.status(200).json(result[0]);
  });
});

app.put("/review/:userId/:productId", (req, res) => {
  const userId = req.params.userId;
  const productId = req.params.productId;
  const { rating, title, description, isEditted } = req.body;
  let sql = `UPDATE reviews 
  SET
    rating = ?, 
    review_title = ?, 
    review_text = ?,
    is_editted = ?
  WHERE customer_id = ? AND product_id = ?`;
  connection.query(
    sql,
    [rating, title, description, isEditted, userId, productId],
    (err, result, fields) => {
      if (err) {
        console.log(err);
        throw err;
      }
      res.status(200).send(result);
    }
  );
});

app.delete("/review/:userId/:productId", (req, res) => {
  const userId = req.params.userId;
  const productId = req.params.productId;
  let sql = `DELETE FROM reviews WHERE customer_id = ? AND product_id = ?`;
  connection.query(sql, [userId, productId], (err, result, fields) => {
    if (err) {
      console.log(err);
      throw err;
    }
    res.status(200).json(result);
  });
});

app.get("/reviews/:productId", (req, res) => {
  const productId = req.params.productId;
  let sql = `SELECT * FROM reviews 
  INNER JOIN users
  ON reviews.customer_id = users.user_id
  WHERE product_id = ${productId}`;
  connection.query(sql, (err, result, fields) => {
    if (err) throw err;
    res.status(200).json(result);
  });
});

app.get("/reviews", (req, res) => {
  const ratingFilter = req.query.ratingFilter;
  let sql = `
  SELECT * FROM reviews
  INNER JOIN users
  ON reviews.customer_id = users.user_id
  INNER JOIN products
  ON reviews.product_id = products.product_id
  ${ratingFilter != 0 ? `WHERE reviews.rating = ${ratingFilter}` : ""}
  `;
  connection.query(sql, (err, result) => {
    if (err) throw err;
    res.status(200).json(result);
  });
});

app.get("/has-user-reviewed-product/:userId/:productId", (req, res) => {
  const productId = req.params.productId;
  const userId = req.params.userId;
  let sql = `CALL HasUserReviewedProduct(${userId}, ${productId}, @hasReviewed)`;
  connection.query(sql, (err, result, fields) => {
    if (err) throw err;
    connection.query(
      "SELECT @hasReviewed AS hasReviewed",
      (err, result, fields) => {
        if (err) throw err;
        res.status(200).json(result[0]);
      }
    );
  });
});

app.get("/ratings-info/:productId", (req, res) => {
  const productId = req.params.productId;
  let sql = `CALL RatingsInfo(${productId})`;
  connection.query(sql, (err, result, fields) => {
    if (err) throw err;
    res.status(200).json(result[0]);
  });
});

app.get("/average-ratings/", (req, res) => {
  let sql = `SELECT product_id, average_rating FROM products WHERE is_deleted = 0`;
  connection.query(sql, (err, result, fields) => {
    if (err) throw err;
    // Create an object where the key is the product_id and value is average_rating
    let resultObj = result.reduce((obj, item) => {
      obj[item.product_id] = item.average_rating;
      return obj;
    }, {});
    res.status(200).json(resultObj);
  });
});

app.post("/wishlist/:userId", (req, res) => {
  const userId = req.params.userId;
  const { productId } = req.body;
  let sql = `INSERT INTO wishlists (customer_id, product_id) VALUES (?, ?)`;
  connection.query(sql, [userId, productId], (err, result, fields) => {
    if (err) throw err;
    res.status(200).json(result);
  });
});

app.delete("/wishlist/:userId/:productId", (req, res) => {
  const userId = req.params.userId;
  const productId = req.params.productId;
  let sql = `DELETE FROM wishlists WHERE customer_id = ? AND product_id = ?`;
  connection.query(sql, [userId, productId], (err, result, fields) => {
    if (err) throw err;
    res.status(200).json(result);
  });
});

app.get("/wishlist/:userId", (req, res) => {
  const userId = req.params.userId;
  let sql = `SELECT * FROM wishlists 
  INNER JOIN products 
  ON wishlists.product_id = products.product_id
  WHERE customer_id = ${userId}`;
  connection.query(sql, (err, result, fields) => {
    if (err) throw err;
    res.status(200).json(result);
  });
});

app.get("/is-in-wishlist/:userId/:productId", (req, res) => {
  const userId = req.params.userId;
  const productId = req.params.productId;
  let sql = `SELECT * FROM wishlists WHERE customer_id = ? AND product_id = ?`;
  connection.query(sql, [userId, productId], (err, result, fields) => {
    if (err) throw err;
    const isInWishlist = result.length > 0;
    res.status(200).json({ isInWishlist });
  });
});

app.get("/orders", (req, res) => {
  // Read the sort order from query parameter, defaulting to 'latest'
  const sortOrder = req.query.sort ? req.query.sort : "latest";
  connection.query(
    "CALL GetOrdersSorted(?)",
    [sortOrder],
    (err, results) => {
      if (err) {
        console.error("Error calling GetOrdersSorted:", err);
        return res.status(500).send("Server error");
      }
      // The stored procedure returns its result set as the first element in the results array
      res.status(200).json(results[0]);
    }
  );
});


app.get("/orders/:orderId", (req, res) => {
  const orderId = req.params.orderId;
  let sql = `
  SELECT * FROM orderdetails
  INNER JOIN products
  ON orderdetails.product_id = products.product_id
  INNER JOIN orders
  ON orderdetails.order_id = orders.order_id
  INNER JOIN users
  ON orders.customer_id = users.user_id
  WHERE orderdetails.order_id = ${orderId}
  `;
  connection.query(sql, (err, result, fields) => {
    if (err) throw err;
    res.status(200).json(result);
  });
});

app.listen(PORT, () => {
  console.log("Listening to port 3001...") 
  ;});
