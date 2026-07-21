# SunDevilConnect

A native iOS application built using **SwiftUI** and the **MVVM architecture** to help Arizona State University students connect with campus life through study sessions, events, internships, and food recommendations.

---

## Overview

SunDevilConnect is designed to provide students with a centralized platform for discovering campus resources and connecting with fellow students.

The application allows users to:

- Discover upcoming campus events
- Create and join study sessions
- Browse internship opportunities
- Explore popular food spots around campus
- Navigate campus locations through an interactive map

The project follows the **Model-View-ViewModel (MVVM)** design pattern to separate business logic from the user interface, improving maintainability and scalability.

---

## Features

### 🏠 Home Dashboard

- Centralized navigation
- Quick access to all application features
- Modern SwiftUI interface

---

### 📚 Study Sessions

- Create new study sessions
- Browse existing study groups
- View session details

---

### 🎉 Campus Events

- View upcoming ASU events
- Explore event information
- Stay connected with campus activities

---

### 💼 Internship Listings

- Browse internship opportunities
- View internship details
- Explore career opportunities for students

---

### 🍔 Food Spots

- Discover restaurants and dining options near campus
- Browse recommended food locations

---

### 🗺 Campus Map

- View important campus locations
- Navigate through points of interest
- Interactive campus experience

---

# Architecture

The project follows the MVVM (Model-View-ViewModel) architecture.

```
Models
    │
    ▼
ViewModels
    │
    ▼
SwiftUI Views
```

This architecture provides:

- Clear separation of concerns
- Reusable business logic
- Improved testability
- Easier maintenance

---

## Project Structure

```
SunDevilConnect
│
├── Models
│   ├── CampusModels.swift
│   └── StudySession.swift
│
├── Services
│   ├── CampusLocationService.swift
│   ├── InternshipService.swift
│   └── MockData.swift
│
├── ViewModels
│   ├── HomeViewModel.swift
│   ├── FeedViewModels.swift
│   ├── CampusMapViewModel.swift
│   └── StudySessionsViewModel.swift
│
├── Views
│   ├── HomeView.swift
│   ├── EventsView.swift
│   ├── FoodSpotsView.swift
│   ├── InternshipsView.swift
│   ├── StudySessionsView.swift
│   ├── CreateStudySessionView.swift
│   └── CampusMapView.swift
│
└── SunDevilConnectApp.swift
```

---

## Technologies Used

- Swift
- SwiftUI
- MVVM Architecture
- Xcode

---

# UML Diagrams

The repository includes:

- Class Diagram
- Use Case Diagram
- MVVM Architecture Diagram

These diagrams document the application's design and architecture.

---

# Application Screenshots

## Home Screen

![Home Screen](HomeScreen.png)

## Campus Events

![Events](Eventss.png)

## Study Sessions

![Study Sessions](StudySession.png)

## Create Study Session

![Create Study Session](CreateStudySession.png)

## Internship Listings

![Internships](Internships.png)

## Food Spots

![Food Spots](FoodSpots.png)

---

## Getting Started

Clone the repository:

```bash
git clone https://github.com/khizer1357/SunDevilConnect.git
```

Open the project:

```text
SunDevilConnect.xcodeproj
```

Run the project using Xcode on an iOS Simulator or a physical device.

---

## Future Improvements

- User authentication
- Real-time backend integration
- Push notifications
- Event registration
- Messaging between students
- Personalized recommendations
- Favorites and bookmarks
- Calendar synchronization

---

## Author

**Khizer Rizwan**

B.S. Computer Science, Arizona State University

GitHub: https://github.com/khizer1357
