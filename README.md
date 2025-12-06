# 🚀 RideShare Backend API

A fully functional ride-sharing backend built with **Spring Boot 3**, **MongoDB**, and **JWT Authentication**. This project demonstrates clean architecture, proper security implementation, input validation, and global exception handling.

---

## 📋 Table of Contents

- [Features](#-features)
- [Tech Stack](#-tech-stack)
- [Project Structure](#-project-structure)
- [Prerequisites](#-prerequisites)
- [Setup Instructions](#-setup-instructions)
- [API Endpoints](#-api-endpoints)
- [Testing with cURL](#-testing-with-curl)
- [Architecture](#-architecture)
- [Security](#-security)

---

## ✨ Features

✅ **User Registration & Login** with JWT authentication  
✅ **Role-based Authorization** (ROLE_USER and ROLE_DRIVER)  
✅ **Request Rides** (Passengers)  
✅ **View Pending Ride Requests** (Drivers)  
✅ **Accept Rides** (Drivers)  
✅ **Complete Rides** (Users/Drivers)  
✅ **View User's Own Rides** (Passengers)  
✅ **Input Validation** with Jakarta Bean Validation  
✅ **Global Exception Handling** with custom error responses  
✅ **BCrypt Password Encoding**  
✅ **Clean Architecture** (Controller → Service → Repository)

---

## 🛠️ Tech Stack

| Technology | Purpose |
|------------|---------|
| **Spring Boot 3.2.0** | Framework |
| **MongoDB** | NoSQL Database |
| **Spring Security** | Authentication & Authorization |
| **JWT (JJWT 0.12.3)** | Token-based Auth |
| **Lombok** | Reduce Boilerplate |
| **Jakarta Validation** | Input Validation |
| **Maven** | Dependency Management |

---

## 📁 Project Structure

```
src/main/java/org/example/rideshare/
├── config/
│   ├── CustomUserDetailsService.java
│   ├── JwtAuthenticationFilter.java
│   └── SecurityConfig.java
├── controller/
│   ├── AuthController.java
│   └── RideController.java
├── dto/
│   ├── AuthResponse.java
│   ├── CreateRideRequest.java
│   ├── LoginRequest.java
│   ├── RegisterRequest.java
│   └── RideResponse.java
├── exception/
│   ├── BadRequestException.java
│   ├── ErrorResponse.java
│   ├── GlobalExceptionHandler.java
│   └── NotFoundException.java
├── model/
│   ├── Ride.java
│   └── User.java
├── repository/
│   ├── RideRepository.java
│   └── UserRepository.java
├── service/
│   ├── AuthService.java
│   └── RideService.java
├── util/
│   └── JwtUtil.java
└── RideshareApplication.java
```

---

## 📦 Prerequisites

Before running this application, ensure you have:

1. **Java 17+** installed
2. **Maven 3.6+** installed
3. **MongoDB** running on `localhost:27017`

### Installing MongoDB (Windows)

1. Download MongoDB from [mongodb.com/try/download/community](https://www.mongodb.com/try/download/community)
2. Install and start MongoDB service
3. Verify it's running:
   ```powershell
   mongosh
   ```

---

## 🚀 Setup Instructions

### 1️⃣ Clone or Navigate to Project

```powershell
cd c:\Users\lostdecimal\Downloads\springboot\rideshare
```

### 2️⃣ Ensure MongoDB is Running

Make sure MongoDB is running on `localhost:27017`. The application will automatically create a database named `rideshare`.

### 3️⃣ Build the Project

```powershell
mvn clean install
```

### 4️⃣ Run the Application

```powershell
mvn spring-boot:run
```

The server will start on **http://localhost:8081**

---

## 🔌 API Endpoints

### 🔐 Authentication Endpoints (Public)

| Method | Endpoint | Description | Required Body |
|--------|----------|-------------|---------------|
| POST | `/api/auth/register` | Register a new user | `{"username":"john","password":"1234","role":"ROLE_USER"}` |
| POST | `/api/auth/login` | Login and get JWT token | `{"username":"john","password":"1234"}` |

**Response Example:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "username": "john",
  "role": "ROLE_USER"
}
```

---

### 🚕 Ride Endpoints (Authenticated)

#### For Users (ROLE_USER)

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| POST | `/api/v1/rides` | Request a new ride | ✅ Bearer Token |
| GET | `/api/v1/user/rides` | Get all my rides | ✅ Bearer Token |
| POST | `/api/v1/rides/{rideId}/complete` | Complete a ride | ✅ Bearer Token |

**Request Ride Body:**
```json
{
  "pickupLocation": "Koramangala",
  "dropLocation": "Indiranagar"
}
```

#### For Drivers (ROLE_DRIVER)

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| GET | `/api/v1/driver/rides/requests` | View all pending rides | ✅ Bearer Token |
| POST | `/api/v1/driver/rides/{rideId}/accept` | Accept a ride | ✅ Bearer Token |
| POST | `/api/v1/rides/{rideId}/complete` | Complete a ride | ✅ Bearer Token |

**Ride Response Example:**
```json
{
  "id": "65a1b2c3d4e5f6g7h8i9j0k1",
  "userId": "65a1b2c3d4e5f6g7h8i9j0k2",
  "driverId": "65a1b2c3d4e5f6g7h8i9j0k3",
  "pickupLocation": "Koramangala",
  "dropLocation": "Indiranagar",
  "status": "ACCEPTED",
  "createdAt": "2025-12-06T06:17:37.000+00:00"
}
```

---

## 🧪 Testing with cURL

### 1️⃣ Register a User

```powershell
curl -X POST http://localhost:8081/api/auth/register `
-H "Content-Type: application/json" `
-d '{\"username\":\"john\",\"password\":\"1234\",\"role\":\"ROLE_USER\"}'
```

### 2️⃣ Register a Driver

```powershell
curl -X POST http://localhost:8081/api/auth/register `
-H "Content-Type: application/json" `
-d '{\"username\":\"driver1\",\"password\":\"abcd\",\"role\":\"ROLE_DRIVER\"}'
```

### 3️⃣ Login as User

```powershell
curl -X POST http://localhost:8081/api/auth/login `
-H "Content-Type: application/json" `
-d '{\"username\":\"john\",\"password\":\"1234\"}'
```

**Save the token from the response!**

### 4️⃣ Create a Ride (User)

```powershell
curl -X POST http://localhost:8081/api/v1/rides `
-H "Authorization: Bearer YOUR_TOKEN_HERE" `
-H "Content-Type: application/json" `
-d '{\"pickupLocation\":\"Koramangala\",\"dropLocation\":\"Indiranagar\"}'
```

### 5️⃣ View Pending Rides (Driver)

First login as driver, then:

```powershell
curl -X GET http://localhost:8081/api/v1/driver/rides/requests `
-H "Authorization: Bearer DRIVER_TOKEN_HERE"
```

### 6️⃣ Accept a Ride (Driver)

```powershell
curl -X POST http://localhost:8081/api/v1/driver/rides/RIDE_ID_HERE/accept `
-H "Authorization: Bearer DRIVER_TOKEN_HERE"
```

### 7️⃣ Complete a Ride (User or Driver)

```powershell
curl -X POST http://localhost:8081/api/v1/rides/RIDE_ID_HERE/complete `
-H "Authorization: Bearer YOUR_TOKEN_HERE"
```

### 8️⃣ View My Rides (User)

```powershell
curl -X GET http://localhost:8081/api/v1/user/rides `
-H "Authorization: Bearer USER_TOKEN_HERE"
```

---

## 🏗️ Architecture

### Clean Architecture Pattern

```
┌──────────────┐
│ Controller   │ ← HTTP Requests
└──────┬───────┘
       │
       ▼
┌──────────────┐
│  Service     │ ← Business Logic
└──────┬───────┘
       │
       ▼
┌──────────────┐
│ Repository   │ ← Data Access
└──────┬───────┘
       │
       ▼
┌──────────────┐
│   MongoDB    │
└──────────────┘
```

### Data Flow

1. **Request** arrives at Controller
2. **Validation** happens via `@Valid` annotations
3. **JWT Filter** authenticates the request
4. **Controller** calls Service layer
5. **Service** contains business logic
6. **Repository** accesses MongoDB
7. **Response** sent back to client

---

## 🔒 Security

### JWT Authentication Flow

```
1. User sends credentials to /api/auth/login
2. Server validates credentials
3. Server generates JWT token with username and role
4. Client stores token
5. Client sends token in Authorization header for all requests
6. JwtAuthenticationFilter validates token
7. Request proceeds if token is valid
```

### Password Security

- Passwords are hashed using **BCrypt** before storage
- Plain text passwords are never stored in the database

### Role-Based Access Control

| Role | Can Access |
|------|-----------|
| **ROLE_USER** | Create rides, view own rides, complete rides |
| **ROLE_DRIVER** | View pending rides, accept rides, complete rides |

---

## 📝 Error Handling

All errors return a structured response:

```json
{
  "error": "VALIDATION_ERROR",
  "message": "Pickup location is required",
  "timestamp": "2025-12-06T06:17:37.123"
}
```

**Error Types:**
- `VALIDATION_ERROR` - Input validation failed
- `NOT_FOUND` - Resource not found
- `BAD_REQUEST` - Invalid request
- `INTERNAL_ERROR` - Server error

---

## 🎯 Ride Status Flow

```
REQUESTED → ACCEPTED → COMPLETED
```

- **REQUESTED**: User creates a ride
- **ACCEPTED**: Driver accepts the ride
- **COMPLETED**: User or Driver marks it complete

---

## 👨‍💻 Author

Built as a student project demonstrating:
- Spring Boot best practices
- Clean architecture
- Secure authentication
- RESTful API design

---

## 📄 License

This project is for educational purposes.

---

## 🤝 Contributing

Feel free to fork this project and enhance it with features like:
- Real-time location tracking
- Payment integration
- Ride ratings
- Driver availability status
- Ride history with pagination

---

**Happy Coding! 🚀**
