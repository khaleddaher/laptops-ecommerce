# 💻 Laptop E-Commerce Project

A simple full-stack JavaScript project that connects a MySQL database with a Node.js (Express) backend and a minimal HTML frontend to display product data.

---

## 📦 Technologies Used

* **Node.js** with **Express** for the backend
* **MySQL** for database
* **HTML/CSS** for frontend visualization
* **Nodemon** for development
* Optional: `.env` file for secure database credentials

---

## 📁 Project Structure

```
LAPTOPS/
├── client/                  # React client (optional)
├── public/
│   └── index.html           # Static HTML to display products
├── style.css                # Styling for the HTML page
├── server/
│   └── index.js             # Express backend server
├── laptopsecommerce.sql     # SQL file to initialize DB
├── .gitignore
├── package.json
├── README.md
```

---

## 🚀 How to Run Locally

1. **Clone the repo**

```bash
git clone https://github.com/yourusername/laptops-ecommerce.git
cd laptops-ecommerce
```

2. **Install dependencies**

```bash
npm install
```

3. **Create MySQL database**

* Open MySQL and run:

```sql
CREATE DATABASE laptopsecommerce;
```

* Then import the schema:

```bash
mysql -u root -p laptopsecommerce < laptopsecommerce.sql
```

4. **Configure DB credentials (optional)**

Create a `.env` file:

```env
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=yourpassword
DB_NAME=laptopsecommerce
```

Update your DB connection in `server/index.js` to use `dotenv`.

5. **Start the server**

```bash
npm start
```

6. **View in browser**

Navigate to: `http://localhost:3001`

---

## 📌 Features

* Connects to a MySQL database
* Fetches and displays product data
* Basic HTML + CSS frontend
* Structured and modular backend

---

