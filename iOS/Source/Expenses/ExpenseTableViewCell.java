package com.example.expenses.ui;

import android.content.Context;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.util.AttributeSet;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.ViewGroup;
import android.widget.LinearLayout;
import android.widget.TextView;

import java.text.DateFormat;
import java.text.NumberFormat;
import java.util.Date;
import java.util.Locale;

public class ExpenseTableViewCell extends LinearLayout {

    private final TextView dateLabel;
    private final TextView categoryLabel;
    private final TextView vendorLabel;
    private final TextView amountLabel;
    private final TextView descriptionLabel;

    private final DateFormat dateFormatter;
    private final NumberFormat currencyFormatter;

    public ExpenseTableViewCell(Context context) {
        super(context);
        init(context);
    }

    public ExpenseTableViewCell(Context context, AttributeSet attrs) {
        super(context, attrs);
        init(context);
    }

    public ExpenseTableViewCell(Context context, AttributeSet attrs, int defStyleAttr) {
        super(context, attrs, defStyleAttr);
        init(context);
    }

    private void init(Context context) {
        setOrientation(HORIZONTAL);
        setLayoutParams(new LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.WRAP_CONTENT));
        setPadding(dpToPx(12), dpToPx(8), dpToPx(12), dpToPx(8));
        setGravity(Gravity.CENTER_VERTICAL);

        // Border and background
        GradientDrawable bg = new GradientDrawable();
        bg.setColor(Color.WHITE);
        bg.setStroke(1, Color.parseColor("#A0A0A0"));
        bg.setCornerRadius(dpToPx(8));
        setBackground(bg);

        Locale locale = Locale.getDefault();
        dateFormatter = DateFormat.getDateInstance(DateFormat.MEDIUM, locale);
        currencyFormatter = NumberFormat.getCurrencyInstance(locale);

        // Date label
        dateLabel = new TextView(context);
        dateLabel.setTextColor(Color.BLACK);
        dateLabel.setTypeface(Typeface.DEFAULT);
        dateLabel.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12f);
        dateLabel.setLayoutParams(new LayoutParams(LayoutParams.WRAP_CONTENT, LayoutParams.WRAP_CONTENT));
        dateLabel.setPadding(dpToPx(6), dpToPx(6), dpToPx(6), dpToPx(6));

        // Center panel (category, vendor, description)
        LinearLayout centerPanel = new LinearLayout(context);
        centerPanel.setOrientation(LinearLayout.VERTICAL);
        centerPanel.setLayoutParams(new LayoutParams(0, LayoutParams.WRAP_CONTENT, 1f));
        centerPanel.setPadding(0, dpToPx(6), 0, dpToPx(6));

        categoryLabel = new TextView(context);
        categoryLabel.setTextColor(Color.BLACK);
        categoryLabel.setTypeface(Typeface.DEFAULT, Typeface.BOLD);
        categoryLabel.setTextSize(TypedValue.COMPLEX_UNIT_SP, 13f);
        categoryLabel.setLayoutParams(new LayoutParams(LayoutParams.WRAP_CONTENT, LayoutParams.WRAP_CONTENT));

        vendorLabel = new TextView(context);
        vendorLabel.setTextColor(Color.DKGRAY);
        vendorLabel.setTypeface(Typeface.DEFAULT, Typeface.NORMAL);
        vendorLabel.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12f);
        vendorLabel.setLayoutParams(new LayoutParams(LayoutParams.WRAP_CONTENT, LayoutParams.WRAP_CONTENT));

        descriptionLabel = new TextView(context);
        descriptionLabel.setTextColor(Color.DKGRAY);
        descriptionLabel.setTypeface(Typeface.DEFAULT, Typeface.NORMAL);
        descriptionLabel.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12f);
        descriptionLabel.setLayoutParams(new LayoutParams(LayoutParams.WRAP_CONTENT, LayoutParams.WRAP_CONTENT));

        centerPanel.addView(categoryLabel);
        centerPanel.addView(vendorLabel);
        centerPanel.addView(descriptionLabel);

        // Amount label
        amountLabel = new TextView(context);
        amountLabel.setTextColor(Color.BLACK);
        amountLabel.setTypeface(Typeface.DEFAULT, Typeface.BOLD);
        amountLabel.setTextSize(TypedValue.COMPLEX_UNIT_SP, 13f);
        amountLabel.setLayoutParams(new LayoutParams(LayoutParams.WRAP_CONTENT, LayoutParams.WRAP_CONTENT));
        amountLabel.setPadding(dpToPx(6), dpToPx(6), dpToPx(6), dpToPx(6));
        amountLabel.setGravity(Gravity.END);

        // Assemble
        LayoutParams dateParams = new LayoutParams(LayoutParams.WRAP_CONTENT, LayoutParams.WRAP_CONTENT);
        addView(dateLabel, dateParams);

        LayoutParams centerParams = new LayoutParams(0, LayoutParams.WRAP_CONTENT, 1f);
        centerParams.setMargins(dpToPx(6), dpToPx(0), dpToPx(6), dpToPx(0));
        addView(centerPanel, centerParams);

        LayoutParams amountParams = new LayoutParams(LayoutParams.WRAP_CONTENT, LayoutParams.WRAP_CONTENT);
        amountParams.setMargins(dpToPx(6), dpToPx(6), dpToPx(6), dpToPx(6));
        addView(amountLabel, amountParams);

        // Initialize accessibility
        setAccessibility(false, "", "", "", "", "");
        setContentDescription("Expense Row");
    }

    public void configure(Expense expense) {
        if (expense == null) {
            prepareForReuse();
            return;
        }
        String dateText = expense.date != null ? dateFormatter.format(expense.date) : "";
        dateLabel.setText(dateText);
        categoryLabel.setText(expense.categoryName != null ? expense.categoryName : "");
        vendorLabel.setText(expense.vendorName != null ? expense.vendorName : "");
        descriptionLabel.setText(expense.description != null ? expense.description : "");

        String amountText = currencyFormatter.format(expense.amount);
        amountLabel.setText(amountText);

        // Accessibility labels per element
        dateLabel.setContentDescription("Date: " + dateText);
        categoryLabel.setContentDescription("Category: " + (expense.categoryName != null ? expense.categoryName : ""));
        vendorLabel.setContentDescription("Vendor: " + (expense.vendorName != null ? expense.vendorName : ""));
        descriptionLabel.setContentDescription("Description: " + (expense.description != null ? expense.description : ""));
        amountLabel.setContentDescription("Amount: " + amountText);

        String acc = String.format(Locale.getDefault(),
                "Expense on %s, category %s, vendor %s, description %s, amount %s",
                dateText,
                expense.categoryName != null ? expense.categoryName : "",
                expense.vendorName != null ? expense.vendorName : "",
                expense.description != null ? expense.description : "",
                amountText);
        this.setContentDescription(acc);

        requestLayout();
        invalidate();
    }

    private void setAccessibility(boolean _unused, String date, String category, String vendor, String description, String amount) {
        dateLabel.setContentDescription("Date: " + date);
        categoryLabel.setContentDescription("Category: " + category);
        vendorLabel.setContentDescription("Vendor: " + vendor);
        descriptionLabel.setContentDescription("Description: " + description);
        amountLabel.setContentDescription("Amount: " + amount);
        this.setContentDescription("Expense Row: " + date + ", " + category + ", " + vendor + ", " + description + ", " + amount);
    }

    public void prepareForReuse() {
        dateLabel.setText("");
        categoryLabel.setText("");
        vendorLabel.setText("");
        descriptionLabel.setText("");
        amountLabel.setText("");
        dateLabel.setContentDescription(null);
        categoryLabel.setContentDescription(null);
        vendorLabel.setContentDescription(null);
        descriptionLabel.setContentDescription(null);
        amountLabel.setContentDescription(null);
        this.setContentDescription(null);
    }

    private int dpToPx(int dp) {
        float density = getResources().getDisplayMetrics().density;
        return Math.round((float) dp * density);
    }

    public static class Expense {
        public Date date;
        public String categoryName;
        public String vendorName;
        public double amount;
        public String description;

        public Expense(Date date, String categoryName, String vendorName, double amount, String description) {
            this.date = date;
            this.categoryName = categoryName;
            this.vendorName = vendorName;
            this.amount = amount;
            this.description = description;
        }
    }
}