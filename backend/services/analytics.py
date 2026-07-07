import pandas as pd
import numpy as np
from sklearn.linear_model import LinearRegression
from sklearn.ensemble import IsolationForest
from typing import List
from models.analytics_schemas import TransactionInput, AnomalyDetail, AnalyticsReportResponse

class AnalyticsService:
    def process_transactions(self, transactions: List[TransactionInput]) -> AnalyticsReportResponse:
        if not transactions:
            return AnalyticsReportResponse(
                top_spend_category=None,
                weekend_heavy=False,
                predicted_monthly_spend={},
                anomalies=[],
                suggested_quest="Start Tracking Your Spends Quest"
            )

        # Convert to DataFrame
        data = [t.model_dump() for t in transactions]
        df = pd.DataFrame(data)
        
        # Ensure date is datetime
        df['date'] = pd.to_datetime(df['date'])
        df['day_of_week'] = df['date'].dt.dayofweek # 0=Mon, 6=Sun
        df['is_weekend'] = df['day_of_week'].isin([5, 6])
        df['month'] = df['date'].dt.to_period('M')

        # 1. Top Spend Category
        category_totals = df.groupby('category')['amount'].sum()
        top_spend_category = category_totals.idxmax() if not category_totals.empty else None

        # 2. Weekend vs Weekday Spend Ratio
        weekend_spend = df[df['is_weekend']]['amount'].sum()
        weekday_spend = df[~df['is_weekend']]['amount'].sum()
        
        # Calculate daily averages (2 weekend days vs 5 weekdays)
        # To be completely accurate, we should count distinct days in the dataset, but a rough ratio is fine for MVP
        unique_weekends = df[df['is_weekend']]['date'].dt.date.nunique()
        unique_weekdays = df[~df['is_weekend']]['date'].dt.date.nunique()
        
        avg_weekend_daily = weekend_spend / unique_weekends if unique_weekends > 0 else 0
        avg_weekday_daily = weekday_spend / unique_weekdays if unique_weekdays > 0 else 0
        
        # Flag if weekend daily average is > 40% higher than weekday
        weekend_heavy = False
        if avg_weekday_daily > 0 and (avg_weekend_daily > avg_weekday_daily * 1.4):
            weekend_heavy = True
        elif avg_weekday_daily == 0 and avg_weekend_daily > 0:
            weekend_heavy = True

        # 3. Predict Next Month's Spending per Category (Linear Regression)
        predicted_monthly_spend = {}
        monthly_cat_spend = df.groupby(['month', 'category'])['amount'].sum().reset_index()
        monthly_cat_spend['month_idx'] = (monthly_cat_spend['month'] - monthly_cat_spend['month'].min()).apply(lambda x: x.n)
        
        for category in df['category'].unique():
            cat_data = monthly_cat_spend[monthly_cat_spend['category'] == category]
            
            if len(cat_data) >= 3: # Need at least 3 months of data to make a reasonable line
                X = cat_data[['month_idx']]
                y = cat_data['amount']
                
                model = LinearRegression()
                model.fit(X, y)
                
                # Predict next month
                next_month_idx = cat_data['month_idx'].max() + 1
                prediction = model.predict([[next_month_idx]])[0]
                
                # Floor at 0
                predicted_monthly_spend[category] = round(max(0, float(prediction)), 2)

        # 4. Anomaly Detection (Isolation Forest)
        anomalies = []
        if len(df) > 5: # Need enough data points
            # Simple 1D anomaly detection on amount
            X_iso = df[['amount']]
            # contamination=0.05 implies we expect ~5% of transactions to be anomalies
            iso = IsolationForest(contamination=0.05, random_state=42)
            df['anomaly'] = iso.fit_predict(X_iso)
            
            # -1 indicates anomaly
            anomaly_df = df[df['anomaly'] == -1]
            
            # Further filter to only highlight unusually HIGH spends, not unusually low
            mean_spend = df['amount'].mean()
            high_anomalies = anomaly_df[anomaly_df['amount'] > mean_spend * 3] # More than 3x the average
            
            for _, row in high_anomalies.iterrows():
                anomalies.append(AnomalyDetail(
                    transaction_id=row['id'],
                    amount=round(float(row['amount']), 2),
                    merchant=row['merchant'],
                    reason=f"Unusually high spend compared to average of ₹{round(mean_spend, 2)}"
                ))

        # 5. Determine Suggested Quest
        suggested_quest = "Consistency is Key Quest" # Default
        
        if len(anomalies) > 0:
            suggested_quest = "Anomaly Avoidance Quest: Keep transactions under control"
        elif weekend_heavy:
            suggested_quest = "No-Spend Saturday Quest: Challenge yourself this weekend!"
        elif top_spend_category == "Food" or top_spend_category == "Dining":
            suggested_quest = "Home Cook Hero Quest: Prep meals to save money"
        elif top_spend_category == "Shopping":
            suggested_quest = "Wardrobe Freeze Quest: No new clothes for 14 days"

        return AnalyticsReportResponse(
            top_spend_category=top_spend_category,
            weekend_heavy=weekend_heavy,
            predicted_monthly_spend=predicted_monthly_spend,
            anomalies=anomalies,
            suggested_quest=suggested_quest
        )

analytics_service = AnalyticsService()
