# PanicGuard - 공황발작 예측 대응 앱

<img width="310" height="468" alt="앱 화면" src="https://github.com/user-attachments/assets/a89c6a57-1bcb-48fa-ae76-7834350e3a73" />
![Uploading image.png…]()
# PanicGuard - 공황발작 예측 대응 앱

공황장애 환자의 위급 상황 대응 및 심리 안정 지원을 위한 모바일 앱

---

## 1. 프로젝트 개요

- 목적: 발작 가능성 예측 및 맞춤형 심리 안정 지원  
- 주요 기능: 발작 위험도 예측, 긴급 도움 요청, 안정 콘텐츠 접근, 케어봇 상담, 일기 기록, 환경/생체 데이터 수집

---

## 2. 개발 환경 및 API

- 프레임워크: Flutter
- 주요언어: Dart
- 데이터베이스: Firebase Firestore   
- 개발 툴: Android Studio  
- 버전 관리: Git & GitHub  
- API/데이터 소스:
  - OpenWeather API: 날씨 데이터  
  - Google Maps API: 위치 정보  
  - Apple Health: 심박수, 수면, 활동량 데이터  

---

## 3. 위험도 계산 방식

- 입력 데이터: 걸음 수, 수면 시간, 소음, 카페인, 기분, 일기 점수  
- 과거 N회 발작 기록 기반 특성 변화 분석  
- 원시 가중치 계산 → 정규화  
- EMA 기반 사용자 맞춤 가중치 업데이트  
- 최종 위험도 = Σ (가중치 × 점수)  
- 위험도 수준: 낮음 / 보통 / 높음
