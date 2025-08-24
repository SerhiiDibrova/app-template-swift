package com.company.invoice.invoicereport.views;

import android.content.Context;
import android.content.res.TypedArray;
import android.graphics.Color;
import android.graphics.drawable.Drawable;
import android.util.AttributeSet;
import android.util.TypedValue;
import android.view.View;
import android.widget.ImageView;
import android.widget.TextView;
import androidx.annotation.Nullable;
import androidx.constraintlayout.widget.ConstraintLayout;
import androidx.core.content.ContextCompat;
import android.text.TextUtils;

public class InvoiceHeaderView extends ConstraintLayout {

    private ImageView logoImageView;
    private TextView companyNameTextView;
    private TextView invoiceTitleTextView;

    private static final int LOGO_WIDTH_DP = 120;
    private static final int LOGO_HEIGHT_DP = 60;

    public InvoiceHeaderView(Context context) {
        super(context);
        init(context);
    }

    public InvoiceHeaderView(Context context, @Nullable AttributeSet attrs) {
        super(context, attrs);
        init(context);
        applyAttributes(context, attrs);
    }

    public InvoiceHeaderView(Context context, @Nullable AttributeSet attrs, int defStyleAttr) {
        super(context, attrs, defStyleAttr);
        init(context);
        applyAttributes(context, attrs);
    }

    private void init(Context context) {
        setPadding(dpToPx(8), dpToPx(8), dpToPx(8), dpToPx(8));
        setLayoutParams(new LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.WRAP_CONTENT));

        logoImageView = new ImageView(context);
        logoImageView.setId(View.generateViewId());
        logoImageView.setScaleType(ImageView.ScaleType.FIT_CENTER);
        logoImageView.setAdjustViewBounds(true);

        ConstraintLayout.LayoutParams logoParams = new ConstraintLayout.LayoutParams(dpToPx(LOGO_WIDTH_DP), dpToPx(LOGO_HEIGHT_DP));
        logoParams.leftToLeft = LayoutParams.PARENT_ID;
        logoParams.startToStart = LayoutParams.PARENT_ID;
        logoParams.topToTop = LayoutParams.PARENT_ID;
        logoParams.bottomToBottom = LayoutParams.PARENT_ID;
        logoParams.setMargins(0, 0, dpToPx(8), 0);
        logoImageView.setLayoutParams(logoParams);
        logoImageView.setContentDescription("invoice_header_logo");

        invoiceTitleTextView = new TextView(context);
        invoiceTitleTextView.setId(View.generateViewId());
        CharSequence invoiceText = context.getString(android.R.string.ok); // placeholder to ensure resources load; actual text set below
        invoiceTitleTextView.setText(context.getString(R.string.invoice_title));
        invoiceTitleTextView.setTypeface(null, android.graphics.Typeface.BOLD);
        int titleColor = resolveColorFromAttr(android.R.attr.textColorPrimary, Color.BLACK);
        invoiceTitleTextView.setTextColor(titleColor);
        invoiceTitleTextView.setTextSize(TypedValue.COMPLEX_UNIT_SP, 14);

        ConstraintLayout.LayoutParams titleParams = new ConstraintLayout.LayoutParams(LayoutParams.WRAP_CONTENT, LayoutParams.WRAP_CONTENT);
        titleParams.endToEnd = LayoutParams.PARENT_ID;
        titleParams.topToTop = LayoutParams.PARENT_ID;
        titleParams.bottomToBottom = LayoutParams.PARENT_ID;
        titleParams.setMargins(0, 0, dpToPx(8), 0);
        invoiceTitleTextView.setLayoutParams(titleParams);
        invoiceTitleTextView.setContentDescription("invoice_header_invoice_title");

        companyNameTextView = new TextView(context);
        companyNameTextView.setId(View.generateViewId());
        companyNameTextView.setTypeface(null, android.graphics.Typeface.BOLD);
        int nameColor = resolveColorFromAttr(android.R.attr.textColorPrimary, Color.BLACK);
        companyNameTextView.setTextColor(nameColor);
        companyNameTextView.setTextSize(TypedValue.COMPLEX_UNIT_SP, 18);
        companyNameTextView.setMaxLines(2);
        companyNameTextView.setEllipsize(TextUtils.TruncateAt.END);

        ConstraintLayout.LayoutParams nameParams = new ConstraintLayout.LayoutParams(LayoutParams.WRAP_CONTENT, LayoutParams.WRAP_CONTENT);
        nameParams.startToEnd = logoImageView.getId();
        nameParams.endToStart = invoiceTitleTextView.getId();
        nameParams.topToTop = LayoutParams.PARENT_ID;
        nameParams.bottomToBottom = LayoutParams.PARENT_ID;
        nameParams.setMargins(dpToPx(8), 0, dpToPx(8), 0);
        companyNameTextView.setLayoutParams(nameParams);
        companyNameTextView.setContentDescription("invoice_header_company_name");

        addView(logoImageView);
        addView(invoiceTitleTextView);
        addView(companyNameTextView);
    }

    private void applyAttributes(Context context, AttributeSet attrs) {
        // Read theme-based attributes if available (e.g., custom colors or fonts)
        if (attrs != null) {
            TypedArray a = context.obtainStyledAttributes(attrs, new int[] {});
            a.recycle();
        }
    }

    public void configure(InvoiceViewModel viewModel) {
        if (viewModel == null) {
            return;
        }
        if (viewModel.companyName != null) {
            companyNameTextView.setText(viewModel.companyName);
        } else {
            companyNameTextView.setText("");
        }

        if (viewModel.logoDrawable != null) {
            logoImageView.setImageDrawable(viewModel.logoDrawable);
            logoImageView.setBackground(null);
        } else {
            logoImageView.setImageDrawable(null);
            int placeholderColor = resolveColorFromAttr(android.R.attr.colorBackground, Color.LTGRAY);
            logoImageView.setBackgroundColor(placeholderColor);
        }
    }

    private int dpToPx(int dp) {
        float density = getResources().getDisplayMetrics().density;
        return Math.round(dp * density);
    }

    private int resolveColorFromAttr(int attr, int fallback) {
        TypedValue value = new TypedValue();
        if (getContext().getTheme().resolveAttribute(attr, value, true)) {
            if (value.type >= TypedValue.TYPE_FIRST_COLOR_INT && value.type <= TypedValue.TYPE_LAST_COLOR_INT) {
                return value.data;
            } else if (value.resourceId != 0) {
                try {
                    return ContextCompat.getColor(getContext(), value.resourceId);
                } catch (Exception ignored) {
                }
            }
        }
        return fallback;
    }

    public static class InvoiceViewModel {
        public final String companyName;
        public final Drawable logoDrawable;

        public InvoiceViewModel(String companyName, Drawable logoDrawable) {
            this.companyName = companyName;
            this.logoDrawable = logoDrawable;
        }

        public InvoiceViewModel(String companyName) {
            this(companyName, null);
        }
    }
}