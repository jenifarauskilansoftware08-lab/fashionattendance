import sys

css_to_append = '''
/* Header Icon Styling */
.header-info-group {
    display: flex;
    align-items: flex-start;
}
.header-icon-container {
    width: 44px;
    height: 44px;
    border-radius: 12px;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 1.25rem;
    flex-shrink: 0;
}
.h1-title {
    font-size: 1.5rem;
    font-weight: 800;
    color: #1e293b;
}
.header-desc {
    font-size: 0.9rem;
    color: #64748b;
    margin: 0;
}

/* Metric Cards Flex Layout */
.metric-cards-row {
    display: flex;
    flex-wrap: wrap;
    gap: 20px;
    margin-bottom: 24px;
}
.metric-card {
    flex: 1 1 calc(20% - 16px);
    min-width: 200px;
    background: white;
    border-radius: 16px;
    padding: 20px;
    border: 1px solid #f1f5f9;
    box-shadow: 0 4px 6px -1px rgba(0,0,0,0.02);
    display: flex;
    align-items: flex-start;
    gap: 16px;
    transition: transform 0.2s, box-shadow 0.2s;
}
.metric-card:hover {
    transform: translateY(-2px);
    box-shadow: 0 10px 15px -3px rgba(0,0,0,0.05);
}
.metric-icon {
    width: 44px;
    height: 44px;
    border-radius: 12px;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 1.25rem;
    flex-shrink: 0;
}
.metric-data {
    display: flex;
    flex-direction: column;
}
.metric-label {
    font-size: 0.8rem;
    color: #64748b;
    font-weight: 700;
    margin-bottom: 4px;
    text-transform: uppercase;
    letter-spacing: 0.05em;
}
.metric-value {
    font-size: 1.25rem;
    font-weight: 800;
    color: #1e293b;
    line-height: 1.2;
    margin-bottom: 2px;
}
.metric-sub {
    font-size: 0.75rem;
    color: #94a3b8;
    font-weight: 500;
}

/* Date filter wrapper fix */
.date-picker-wrapper {
    display: flex;
    flex-direction: column;
}
'''

with open('Content/OnDutyLedger.css', 'a', encoding='utf-8') as f:
    f.write(css_to_append)

print('Appended styles to OnDutyLedger.css')
