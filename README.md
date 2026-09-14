# Leueil Shem Naranjo
## INF 231
## CTADMOBL Advance Mobile Programming

A new Flutter project that focuses on advanced topics. Covering the mobile to web transactions.

## Lab Activity 2:
This activity introduces the Service Pattern by separating API calls from UI logic. The service handles data fetching, the model parses raw payloads into Dart objects, and the screen renders the output—keeping the codebase organized rather than crammed into a single file.

## Lab Activity 3:
Following a Service-based Separation of Concerns pattern, detail_screen.dart triggers the cart service to fetch single-item data by performing an asynchronous GET request to /carts/:id using a dynamic ID parameter. The service handles the API communication, deserializes the JSON response into a typed Cart model using Cart.fromJson, and returns it to detail_screen.dart to cleanly render the specific cart's details.

## Lab Activity 4
This project implements a modular architecture that enforces a clear separation of concerns among the data models, service layers, and UI screens. To render the `profile_screen`, the view requests data via the profile service, which queries the API endpoint and maps the response into a structured `User` model for safe display. This updated pattern decouples network logic from presentation components, resulting in cleaner and more maintainable code. Furthermore, the `cart_screen` utilizes the persisted user ID from local state to call the cart service, allowing the application to fetch and render the specific cart data associated with that user.

## Lab Activity 5:
This activity expands authentication by integrating Firebase Authentication alongside the existing DummyJSON API service. The workflow begins at `signin_screen.dart`, where users can switch between DummyJSON (authenticating via an HTTP POST request to `https://dummyjson.com/auth/login`) and Firebase Auth (authenticating directly via `FirebaseAuth.signInWithEmailAndPassword`). For registration, users navigate to `signup_screen.dart`, which gathers profile fields based on the DummyJSON user schema (`fName`, `lName`, `age`, `contactNo`, `username`, `emailAddress`, and `password`) to create credentials through `FirebaseAuth.createUserWithEmailAndPassword`, update the user's display name, and cache the session locally. The main idea of the `UserService` implementation is to act as a centralized facade and state manager that abstracts network requests, Firebase Auth SDK operations, and local `SharedPreferences` persistence away from the UI widgets. This design enables `profile_screen.dart` and `settings_screen.dart` to query `getUserData()` and manage account lifecycle actions—such as updating usernames, resetting passwords, deleting accounts, and executing complete logouts—regardless of the underlying auth provider. Integrating Firebase into this laboratory provides significant benefits: it delivers secure client-side authentication, automatic token refresh and lifecycle management, robust security rules, and full support for real-time auth state changes and account management without requiring manual backend server implementation.