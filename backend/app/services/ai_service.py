from typing import Dict, Any, List
import datetime

class AIService:
    @staticmethod
    def generate_chat_response(
        user_message: str,
        user_name: str = "User",
        user_currency: str = "$",
        expenses: List[Dict[str, Any]] = None,
        monthly_budget: float = 3000.0,
        chat_history: List[Dict[str, Any]] = None
    ) -> Dict[str, Any]:
        """
        Context-aware 24/7 Financial Assistant.
        Analyzes user expenses, budget context, and query intent to deliver tailored advice.
        """
        expenses = expenses or []
        user_message_lower = user_message.lower()

        # Calculate live spending stats
        total_spent = sum(float(e.get("amount", 0)) for e in expenses)
        remaining_budget = max(0.0, monthly_budget - total_spent)
        budget_percent = (total_spent / monthly_budget * 100) if monthly_budget > 0 else 0

        category_totals: Dict[str, float] = {}
        for e in expenses:
            cat = e.get("category_name") or "Uncategorized"
            category_totals[cat] = category_totals.get(cat, 0.0) + float(e.get("amount", 0))

        top_category = max(category_totals.items(), key=lambda x: x[1])[0] if category_totals else "None"
        top_cat_amount = category_totals.get(top_category, 0.0)

        reply_content = ""
        suggestions = []
        chart_data = None

        if any(w in user_message_lower for w in ["summary", "overview", "total", "spend", "spent"]):
            reply_content = (
                f"Hello {user_name}! 📊 Here is your current financial snapshot:\n\n"
                f"• **Total Spent**: {user_currency}{total_spent:,.2f}\n"
                f"• **Monthly Budget**: {user_currency}{monthly_budget:,.2f}\n"
                f"• **Budget Utilized**: {budget_percent:.1f}%\n"
                f"• **Remaining Budget**: {user_currency}{remaining_budget:,.2f}\n"
            )
            if top_category != "None":
                reply_content += f"• **Highest Category**: {top_category} ({user_currency}{top_cat_amount:,.2f})\n"
            
            if budget_percent > 85:
                reply_content += "\n⚠️ **Warning**: You've used over 85% of your monthly budget. Consider reducing non-essential shopping."
            else:
                reply_content += "\n✅ Great job staying within your budget limits!"

            suggestions = ["Show category breakdown", "How to save more money?", "Recent receipt analysis"]

        elif any(w in user_message_lower for w in ["category", "breakdown", "categories", "where"]):
            if not category_totals:
                reply_content = f"You haven't logged any expenses yet! Tap the '+' button or scan a receipt to get started."
            else:
                breakdown_lines = [f"• **{cat}**: {user_currency}{amt:,.2f} ({amt/total_spent*100:.1f}%)" for cat, amt in category_totals.items()]
                reply_content = f"Here is your breakdown by category:\n\n" + "\n".join(breakdown_lines)
                chart_data = {
                    "type": "pie",
                    "categories": category_totals
                }
            suggestions = ["Show budget limits", "Analyze food expenses", "Give me savings tips"]

        elif any(w in user_message_lower for w in ["food", "dining", "groceries", "restaurant"]):
            food_spent = category_totals.get("Food & Dining", 0.0) + category_totals.get("Food", 0.0)
            reply_content = (
                f"🍕 **Food & Dining Spending**: {user_currency}{food_spent:,.2f}\n"
                f"This makes up {(food_spent/total_spent*100) if total_spent > 0 else 0:.1f}% of your total spending.\n\n"
                f"💡 **Tip**: Preparing meals at home 2 extra days per week can save you around {user_currency}120/month!"
            )
            suggestions = ["Show all expenses", "Set food budget limit", "Scan receipt"]

        elif any(w in user_message_lower for w in ["save", "saving", "tips", "advice", "budget"]):
            reply_content = (
                f"💡 **Personalized Financial Coaching for {user_name}**:\n\n"
                f"1. **50/30/20 Rule**: Allocate 50% for Needs, 30% for Wants, and 20% for Savings.\n"
                f"2. **Top Expense Alert**: Your highest spending is currently in **{top_category}** ({user_currency}{top_cat_amount:,.2f}). Trim 10% here to save {user_currency}{top_cat_amount*0.1:,.2f} this month.\n"
                f"3. **Subscription Audit**: Check recurring subscriptions like Netflix/Spotify that you might not be using actively.\n"
                f"4. **Emergency Fund Target**: Try to maintain {user_currency}{monthly_budget * 3:,.2f} (3 months of expenses) in liquid savings."
            )
            suggestions = ["Set monthly budget", "Check category breakdown", "Scan receipt"]

        else:
            reply_content = (
                f"I'm your 24/7 AI Financial Advisor! 🤖\n\n"
                f"I can help you analyze your spending habits, scan receipt images, project savings, or set category budgets.\n\n"
                f"You currently have {len(expenses)} transactions logged totaling {user_currency}{total_spent:,.2f}."
            )
            suggestions = ["Summarize my spending", "Show category breakdown", "Give me savings tips"]

        return {
            "response": reply_content,
            "suggestions": suggestions,
            "chart_data": chart_data,
            "financial_context": {
                "total_spent": total_spent,
                "remaining_budget": remaining_budget,
                "top_category": top_category
            }
        }

    @staticmethod
    def generate_insights(expenses: List[Dict[str, Any]], monthly_budget: float = 3000.0, user_currency: str = "$") -> Dict[str, Any]:
        """Generates super dashboard analytics & AI dynamic insights."""
        total_spent = sum(float(e.get("amount", 0)) for e in expenses)
        count = len(expenses)
        avg_per_transaction = (total_spent / count) if count > 0 else 0.0

        # Category group
        cat_map: Dict[str, float] = {}
        for e in expenses:
            cat = e.get("category_name") or "Uncategorized"
            cat_map[cat] = cat_map.get(cat, 0.0) + float(e.get("amount", 0))

        # Health score calculation (0 to 100)
        usage_ratio = (total_spent / monthly_budget) if monthly_budget > 0 else 0
        if usage_ratio <= 0.5:
            health_score = 95
            health_status = "Excellent"
        elif usage_ratio <= 0.8:
            health_score = 82
            health_status = "Good"
        elif usage_ratio <= 1.0:
            health_score = 65
            health_status = "Moderate"
        else:
            health_score = 40
            health_status = "Over Budget Warning"

        ai_tips = []
        if usage_ratio > 0.8:
            ai_tips.append(f"⚠️ You are close to your {user_currency}{monthly_budget:,.2f} budget limit ({usage_ratio*100:.0f}% used).")
        else:
            ai_tips.append(f"🎉 On track! You have {user_currency}{(monthly_budget - total_spent):,.2f} remaining for this month.")

        if "Food & Dining" in cat_map and cat_map["Food & Dining"] > total_spent * 0.35:
            ai_tips.append("🍔 Food & Dining accounts for over 35% of total spend. Consider cooking at home.")

        if count > 5:
            ai_tips.append(f"📈 Average transaction value is {user_currency}{avg_per_transaction:.2f}.")

        return {
            "total_spent": total_spent,
            "monthly_budget": monthly_budget,
            "remaining_budget": max(0.0, monthly_budget - total_spent),
            "budget_usage_percent": round(usage_ratio * 100, 1),
            "health_score": health_score,
            "health_status": health_status,
            "total_transactions": count,
            "avg_transaction_amount": round(avg_per_transaction, 2),
            "category_breakdown": cat_map,
            "ai_tips": ai_tips
        }
