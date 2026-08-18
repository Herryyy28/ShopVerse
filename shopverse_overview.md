# Shopverse - Project Overview

This document provides a comprehensive overview of the **Shopverse** project, a highly advanced and feature-rich Flutter e-commerce application. It is designed to help other AI models (like Claude AI) quickly understand the architecture, technologies, file structure, and core features of the app.

## 1. Tech Stack & Dependencies
The project is built using Flutter (SDK `^3.12.1`) and uses a modern stack for state management, backend, and specialized features.

- **State Management**: `provider` (^6.1.1)
- **Backend & Database**: Firebase ecosystem (`firebase_core`, `cloud_firestore`, `firebase_auth`, `firebase_messaging`, `firebase_app_check`)
- **Payments**: `flutter_stripe`
- **Location & Mapping**: `geolocator`, `google_maps_flutter`
- **AR/VR & Multimedia**: `model_viewer_plus` (3D Models), `imageview360` (360 views), `video_player`, `speech_to_text`
- **Local Storage**: `shared_preferences`, `flutter_secure_storage`
- **Networking & Realtime**: `http`, `socket_io_client`
- **UI & Animations**: `google_fonts`, `lottie`, `shimmer`, `confetti`
- **Camera & Scanning**: `image_picker`, `mobile_scanner`, `file_picker`

## 2. Directory Structure (`lib/`)
The application follows a clean, feature-driven and service-oriented architecture.

### `core/`
Contains global elements like theming (`theme/`).

### `models/`
Defines the data structures of the application. Key models include:
- `user_model.dart`, `product.dart`, `order_model.dart`, `category_model.dart`
- specialized models: `chat_message.dart`, `shoppable_video.dart`, `shopping_memory.dart`, `price_history.dart`

### `providers/`
Handles the business logic and state for different domains.
- `auth_provider.dart`, `user_provider.dart`
- `product_provider.dart`, `category_provider.dart`, `review_provider.dart`
- `cart_provider.dart`, `order_provider.dart`, `wallet_provider.dart`, `coupon_provider.dart`
- `feed_provider.dart`, `location_provider.dart`, `notification_provider.dart`

### `services/`
Handles external API communications, AI, and complex backend logic.
- **Firebase/Core**: `firebase_service.dart`, `secure_storage_service.dart`
- **AI & Intelligence**: `ai_service.dart`, `cart_intelligence_service.dart`, `price_intelligence_service.dart`
- **Delivery & Chat**: `delivery_tracking_service.dart`, `chat_service.dart`
- **Payments**: `payment_checkout_service.dart`
- **Notifications**: `smart_notification_service.dart`

### `widgets/`
Contains reusable and highly customized UI components.
- **Shopping**: `product_card.dart`, `cart_drawer.dart`, `drag_to_buy_slider.dart`
- **Gamification/Deals**: `mystery_deal_spinner.dart`, `flash_deal_radar.dart`, `bargain_arena_widget.dart`
- **AR/Multimedia**: `ar_preview_dialog.dart`, `view_360_dialog.dart`, `video_preview_dialog.dart`, `voice_visualizer_dialog.dart`
- **AI/Smart Widgets**: `shopverse_ai_agent_sheet.dart`, `smart_alternatives_widget.dart`, `autopilot_restock_widget.dart`
- **Utilities**: `barcode_scanner_dialog.dart`, `price_comparison_graph.dart`, `delivery_eta_banner.dart`

### `screens/`
Organized by functional domains:
- **`auth/`**: `login_screen.dart`, `signup_screen.dart`, `portal_login_screen.dart`, `onboarding_screen.dart`, `splash_screen.dart`
- **`shop/`**: The core shopping experience. Includes standard screens (`home_screen.dart`, `product_details_screen.dart`, `search_screen.dart`) and highly advanced ones:
  - **AR/Spatial**: `ar_dimension_calculator.dart`, `virtual_tryon_screen.dart`, `spatial_room_screen.dart`
  - **Engagement**: `shoppable_feed_screen.dart`, `video_feed_screen.dart`, `mystery_box_screen.dart`, `balloon_pop_screen.dart`
  - **Collaboration**: `shared_cart_screen.dart`, `group_registry_screen.dart`
  - **Customization**: `recipe_builder_screen.dart`, `variant_designer_screen.dart`
- **`checkout/`**, **`delivery/`**, **`profile/`**, **`admin/`**, **`intelligence/`** (contains `smart_hub_screen.dart`).

## 3. Core Features & Capabilities

1. **Intelligent Shopping & AI**:
   - The app has an AI agent (`shopverse_ai_agent_sheet.dart`) and intelligent services (`ai_service.dart`).
   - It performs cart and price intelligence (suggesting alternatives, tracking price history).

2. **AR & Spatial Commerce**:
   - Users can visualize products in their room (`spatial_room_screen.dart`, `ar_preview_dialog.dart`).
   - Virtual Try-On and dimension calculators.
   - 360-degree product views.

3. **Gamification & Deals**:
   - "Bargain Arena", "Flash Deal Radar", and "Mystery Deal Spinner" widgets.
   - Mystery box and balloon pop screens to keep users engaged.

4. **Social & Collaborative Shopping**:
   - Shared carts and group registries allow multiple users to shop together.
   - Shoppable video feeds (TikTok-style shopping).

5. **Advanced E-Commerce Operations**:
   - Full delivery tracking with ETA banners.
   - Wallet recharge system, premium states, and subscription schedulers.
   - Complete checkout and payment flow via Stripe.

## 4. How to Contribute to this Project
If you are an AI assistant analyzing this project, note that the architecture strictly separates UI (`screens/`, `widgets/`), State (`providers/`), Data (`models/`), and External integrations (`services/`). Any new feature should:
1. Define the data structure in `models/`.
2. Implement backend/API logic in `services/`.
3. Manage state via `providers/` and connect it with `MultiProvider` in `main.dart`.
4. Build the UI in `screens/` and abstract reusable parts into `widgets/`.
