import re

with open('empAttendance.aspx', 'r', encoding='utf-8') as f:
    text = f.read()

# 1. Insert CSS and JS
links = """        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
        <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
        <!-- MDTimePicker for Material Design Time Picker -->
        <link href="https://cdn.jsdelivr.net/gh/dmuy/MDTimePicker@2.0.0/dist/mdtimepicker.css" rel="stylesheet">
        <script src="https://cdn.jsdelivr.net/gh/dmuy/MDTimePicker@2.0.0/dist/mdtimepicker.js"></script>"""
text = text.replace('<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">\n        <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>', links)

# 2. Update calcPermHours
new_calc = """function parseTimeStr(timeStr) {
                        if (!timeStr) return 0;
                        var match = timeStr.match(/(\\d+):(\\d+)\\s*(AM|PM)?/i);
                        if (!match) return 0;
                        var h = parseInt(match[1]);
                        var m = parseInt(match[2]);
                        var ampm = match[3] ? match[3].toUpperCase() : null;
                        if (ampm === 'PM' && h < 12) h += 12;
                        if (ampm === 'AM' && h === 12) h = 0;
                        return h * 60 + m;
                    }

                    function calcPermHours() {
                        var fromVal = document.getElementById('<%= reqPermFrom.ClientID %>').value;
                        var toVal = document.getElementById('<%= reqPermTo.ClientID %>').value;
                        var txtTaken = document.getElementById('txtTakenHours');
                        var txtExtra = document.getElementById('txtExtraHours');
                        var exceedBox = document.getElementById('permExceedBox');

                        if (fromVal && toVal) {
                            var fMins = parseTimeStr(fromVal);
                            var tMins = parseTimeStr(toVal);

                            var diffMins = tMins - fMins;
                            if (diffMins < 0) diffMins += 24 * 60; // Next day

                            var diffHrs = diffMins / 60;
                            txtTaken.innerText = diffHrs.toFixed(1) + " Hours";

                            if (diffHrs > 2) {
                                var extra = diffHrs - 2;
                                txtExtra.innerText = extra.toFixed(1);
                                exceedBox.style.display = 'flex';
                            } else {
                                exceedBox.style.display = 'none';
                            }
                        } else {
                            txtTaken.innerText = "0 Hours";
                            exceedBox.style.display = 'none';
                        }
                    }"""

text = re.sub(r'function calcPermHours\(\) \{[\s\S]*?\}\s*(?=\n\s*(//|<|function))', lambda m: new_calc + '\n\n', text)

# 3. Replace flatpickr timepicker with mdtimepicker
old_init = """                    // Initialize Time Pickers with AM/PM support
                    flatpickr(".timepicker", {
                        enableTime: true,
                        noCalendar: true,
                        dateFormat: "H:i",
                        altInput: true,
                        altFormat: "h:i K",
                        allowInput: true,
                        disableMobile: true,
                        onChange: function (selectedDates, dateStr, instance) {
                            if (instance && instance.input && (
                                instance.input.id === '<%= reqPermFrom.ClientID %>' ||
                                instance.input.id === '<%= reqPermTo.ClientID %>')) {
                                calcPermHours();
                            }
                            if (typeof updateSummaryData === 'function') updateSummaryData();
                        }
                    });"""

new_init = """                    // Initialize Material Design Time Pickers
                    if (typeof mdtimepicker === 'function') {
                        mdtimepicker('.timepicker', {
                            format: 'hh:mm tt',
                            clearBtn: true,
                            events: {
                                timeChanged: function (data) {
                                    calcPermHours();
                                    if (typeof updateSummaryData === 'function') updateSummaryData();
                                }
                            }
                        });
                    }"""
text = text.replace(old_init, new_init)

# 4. Replace flatpickr timepicker in mleShowForm
old_mle = """                        if (typeof flatpickr === 'function') {
                            var el = document.getElementById('mleOutTime');
                            if (el && !el._flatpickr) {
                                flatpickr(el, {
                                    enableTime: true,
                                    noCalendar: true,
                                    dateFormat: 'H:i',
                                    altInput: true,
                                    altFormat: 'h:i K',
                                    allowInput: true,
                                    disableMobile: true
                                });
                            }
                        }"""
new_mle = """                        if (typeof mdtimepicker === 'function') {
                            var el = document.getElementById('mleOutTime');
                            if (el) {
                                mdtimepicker(el, {
                                    format: 'hh:mm tt',
                                    clearBtn: true
                                });
                            }
                        }"""
text = text.replace(old_mle, new_mle)

with open('empAttendance.aspx', 'w', encoding='utf-8') as f:
    f.write(text)
print("empAttendance.aspx patched successfully.")
