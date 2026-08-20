# Leueil Shem Naranjo
## INF 231
## CTADMOBL Advance Mobile Programming

A new Flutter project that focuses on advanced topics. Covering the mobile to web transactions.

## Lab Activity 2:
This activity introduces the Service Pattern by separating API calls from UI logic. The service handles data fetching, the model parses raw payloads into Dart objects, and the screen renders the output—keeping the codebase organized rather than crammed into a single file.

## Lab Activity 3:
Following a Service-based Separation of Concerns pattern, detail_screen.dart triggers the cart service to fetch single-item data by performing an asynchronous GET request to /carts/:id using a dynamic ID parameter. The service handles the API communication, deserializes the JSON response into a typed Cart model using Cart.fromJson, and returns it to detail_screen.dart to cleanly render the specific cart's details.
