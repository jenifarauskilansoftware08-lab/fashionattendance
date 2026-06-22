import re

css_to_insert = """
            /* Column Filter Trigger and Dropdown Styles */
            .col-filter-container {
                display: flex;
                align-items: center;
                gap: 8px;
                position: relative;
                width: 100%;
            }

            .filter-trigger {
                cursor: pointer;
                width: 24px;
                height: 24px;
                background: #f1f5f9;
                border-radius: 6px;
                display: flex;
                align-items: center;
                justify-content: center;
                color: #64748b;
                transition: 0.2s;
                font-size: 0.8rem;
            }

            .filter-trigger:hover {
                background: #e2e8f0;
                color: #0f172a;
            }

            .filter-dropdown {
                display: none;
                position: absolute;
                top: calc(100% + 10px);
                left: 0;
                background: white;
                border: 1px solid #e2e8f0;
                border-radius: 12px;
                box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.1), 0 8px 10px -6px rgba(0, 0, 0, 0.1);
                padding: 12px;
                z-index: 1000;
                text-transform: none;
                letter-spacing: normal;
                min-width: 180px;
            }

            .filter-dropdown.pull-right {
                left: auto;
                right: 0;
            }

            .filter-dropdown input[type="text"] {
                width: 100%;
                padding: 6px 10px;
                border: 1px solid #e2e8f0;
                border-radius: 6px;
                font-size: 0.8rem;
                outline: none;
                color: #1e293b;
                font-weight: 500;
            }

            .filter-dropdown input[type="text"]:focus {
                border-color: #6366f1;
                box-shadow: 0 0 0 2px rgba(99, 102, 241, 0.15);
            }

            .dropdown-header-title {
                font-size: 0.7rem;
                font-weight: 800;
                color: #94a3b8;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                margin-bottom: 8px;
                padding-bottom: 4px;
                border-bottom: 1px solid #f1f5f9;
            }

            .dropdown-checkbox-item {
                display: flex;
                align-items: center;
                gap: 8px;
                padding: 6px 4px;
                cursor: pointer;
                font-size: 0.8rem;
                color: #334155;
                font-weight: 600;
            }

            .dropdown-checkbox-item input[type="checkbox"] {
                cursor: pointer;
                accent-color: #6366f1;
            }

            .dropdown-checkbox-item label {
                cursor: pointer;
                margin: 0;
            }

            .dropdown-checkbox-item:hover {
                background: #f8fafc;
                border-radius: 4px;
            }

            .filter-dropdown.show {
                display: block !important;
            }
"""

with open('OTApproval.aspx', 'r', encoding='utf-8') as f:
    text = f.read()

# Check if it's already there
if '.col-filter-container' not in text:
    # Insert right before </style>
    text = text.replace('</style>', css_to_insert + '\n        </style>')
    
    with open('OTApproval.aspx', 'w', encoding='utf-8') as f:
        f.write(text)
    print("Patched OTApproval.aspx CSS")
else:
    print("Already patched CSS")
