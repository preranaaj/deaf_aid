# BridgeHear App Architecture

## Overview
BridgeHear is a comprehensive mobile app designed for deaf and hard-of-hearing users, providing real-time communication tools, sound alerts, and accessibility features.

## Core Features

### 1. Live Captions/Transcription
- Real-time speech-to-text conversion
- Visual display of spoken words
- Support for multiple speakers with identification
- Customizable caption appearance

### 2. Two-Way Conversation
- Text-to-speech for deaf users to communicate
- Speech-to-text for hearing users' responses  
- Sign language gesture recognition (simplified version)
- Visual feedback for sign language communication
- Speaker identification and differentiation

### 3. Sound Alerts & Warnings
- Environmental sound detection (doorbell, alarm, siren, etc.)
- Visual alerts (screen flash)
- Vibration patterns for different sounds
- Customizable alert preferences
- Sound history and logging

### 4. Phone Call Features
- Text-to-speech during calls
- Speech-to-text display during calls
- Real-time conversation transcription
- Call history with transcripts

### 5. Meeting Transcription & Summary
- Long conversation recording
- Meeting transcript generation
- AI-powered summarization
- Export and sharing capabilities

### 6. Settings & Customization
- Caption font size, style, and speed
- Vibration patterns customization
- Alert preferences
- Accessibility options

## Technical Architecture

### File Structure
- `models/` - Data models for conversations, alerts, settings
- `services/` - Core services for speech, audio, storage
- `screens/` - Main UI screens
- `widgets/` - Reusable UI components
- `utils/` - Helper functions and constants

### Key Components
1. **HomePage** - Main dashboard with feature access
2. **LiveCaptionsScreen** - Real-time transcription
3. **ConversationScreen** - Two-way communication
4. **SoundAlertsScreen** - Alert management and monitoring
5. **TranscriptScreen** - Meeting transcription and summaries
6. **SettingsScreen** - User preferences and customization

### Data Models
- `ConversationMessage` - Individual messages with speaker info
- `SoundAlert` - Sound detection events
- `UserSettings` - App preferences and customization
- `Transcript` - Saved conversation records

### Services
- `SpeechService` - Speech recognition and synthesis
- `AudioService` - Audio recording and playback
- `AlertService` - Sound detection and notification
- `StorageService` - Local data persistence
- `SettingsService` - User preference management

## Implementation Plan

### Phase 1: Core Structure & Navigation
- Set up main app structure
- Implement navigation between screens
- Create basic UI layouts
- Set up theme and styling

### Phase 2: Live Captions
- Implement speech-to-text functionality
- Create real-time caption display
- Add speaker identification
- Implement caption customization

### Phase 3: Two-Way Conversation
- Add text-to-speech functionality
- Create conversation interface
- Implement sign language gesture detection
- Add visual feedback systems

### Phase 4: Sound Alerts
- Implement environmental sound detection
- Create alert notification system
- Add vibration and visual feedback
- Implement alert customization

### Phase 5: Additional Features
- Add phone call integration
- Implement meeting transcription
- Create summary generation
- Add export capabilities

### Phase 6: Settings & Polish
- Complete settings implementation
- Add accessibility features
- Optimize performance
- Final UI polish and testing

## Dependencies
- `speech_to_text` - Speech recognition
- `flutter_tts` - Text-to-speech
- `audio_session` - Audio management
- `flutter_local_notifications` - Notifications
- `vibration` - Haptic feedback
- `shared_preferences` - Settings storage
- `permission_handler` - System permissions
- `camera` - Camera access for sign language