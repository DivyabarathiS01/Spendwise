# SpendWise – Personal Expense Tracker

SpendWise is a personal expense tracker that I developed to make managing money easier. It allows users to record their income and expenses, keep track of their spending, and check their available balance.

## What can you do with SpendWise?

- Create an account and log in securely.
- Add income whenever money comes in.
- Record expenses whenever money is spent.
- Edit or delete income and expense records.
- Set and update your opening balance.
- View total income, total expenses, and current balance.
- Check recent transactions in one place.

## Technologies I Used

- **Frontend:** Flutter and Dart
- **Backend:** Python, Django, Django REST Framework
- **Database:** SQLite
- **Authentication:** JWT

## How I Built It

I used Flutter to build the user interface and Django REST Framework to handle the backend and API operations. I connected both parts so that users can manage their financial records through the application.

## What I Learned

While developing SpendWise, I gained practical experience in building REST APIs, connecting a Flutter application with a backend, implementing user authentication, and managing data using SQLite.

## Running the Project

**Frontend**
```bash
flutter pub get
flutter run
```

Backend
```bash
cd backend
python manage.py migrate
python manage.py runserver
```