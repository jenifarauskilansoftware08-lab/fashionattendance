import re

with open('empLeaveLedger.aspx.vb', 'r', encoding='utf-8') as f:
    text = f.read()

# Replace the sorting and data binding section
start_pattern = r'Dim sortedLeaves = filteredLeaves\.OrderByDescending\(Function\(l\)'
end_pattern = r'rptLeaveEntries\.DataBind\(\)'

replacement = '''        Dim sortedLeaves = filteredLeaves.OrderBy(Function(l)
                                                           Dim pDate = l.GetType().GetProperty("FromDate").GetValue(l, Nothing)
                                                           Return If(pDate IsNot Nothing, CType(pDate, DateTime), DateTime.MinValue)
                                                       End Function).ToList()

        ' Calculate CL Logic
        Dim clUsageTracker As New Dictionary(Of String, Double)()
        Dim finalDisplayLeaves As New List(Of Object)()

        For Each l In sortedLeaves
            Dim empId = l.GetType().GetProperty("EmployeeId").GetValue(l, Nothing).ToString()
            Dim fDateObj = l.GetType().GetProperty("FromDate").GetValue(l, Nothing)
            Dim fDate = If(fDateObj IsNot Nothing, CType(fDateObj, DateTime), DateTime.MinValue)
            Dim daysCountStr = l.GetType().GetProperty("DaysCount").GetValue(l, Nothing).ToString()
            
            Dim calcDur As Double = 1
            If daysCountStr.Contains(" ") Then Double.TryParse(daysCountStr.Split(" "c)(0), calcDur)

            Dim emp = Attendance.Employees.FirstOrDefault(Function(e) e.Id.Equals(empId, StringComparison.OrdinalIgnoreCase))
            
            Dim isEligibleForCL As Boolean = False
            If emp IsNot Nothing AndAlso Not String.IsNullOrEmpty(emp.JoinedDate) Then
                Dim jDate As DateTime
                Dim formats As String() = {"dd-MM-yyyy", "MM-dd-yyyy", "yyyy-MM-dd", "dd/MM/yyyy", "MM/dd/yyyy", "d-M-yyyy", "M/d/yyyy"}
                If DateTime.TryParseExact(emp.JoinedDate, formats, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, jDate) Then
                    If jDate > DateTime.MinValue AndAlso fDate >= jDate.AddMonths(6) Then
                        isEligibleForCL = True
                    End If
                ElseIf DateTime.TryParse(emp.JoinedDate, jDate) Then
                    If jDate > DateTime.MinValue AndAlso fDate >= jDate.AddMonths(6) Then
                        isEligibleForCL = True
                    End If
                End If
            End If

            Dim deductionDays As Double = calcDur
            Dim clAppliedStr As String = "-"
            
            If isEligibleForCL Then
                Dim monthKey = empId.ToLower() & fDate.ToString("yyyyMM")
                Dim accumulatedCL As Double = 0
                If clUsageTracker.ContainsKey(monthKey) Then accumulatedCL = clUsageTracker(monthKey)

                Dim remainingCL = Math.Max(0.0, 1.0 - accumulatedCL) ' 1 free leave per month
                If remainingCL > 0 Then
                    Dim freeApplied = Math.Min(calcDur, remainingCL)
                    deductionDays = calcDur - freeApplied
                    clUsageTracker(monthKey) = accumulatedCL + freeApplied
                    clAppliedStr = freeApplied.ToString() & If(freeApplied = 1, " Day", " Days")
                End If
            End If

            Dim deductionAmountStr As String = "0.00"
            If deductionDays > 0 AndAlso emp IsNot Nothing AndAlso emp.BaseSalary > 0 Then
                Dim dailyRate As Decimal = emp.BaseSalary / 30D
                Dim amount As Decimal = CDec(deductionDays) * dailyRate
                deductionAmountStr = "₹" & amount.ToString("N2")
            ElseIf deductionDays > 0 Then
                deductionAmountStr = "₹" & (deductionDays * 500).ToString("N2") ' Fallback
            Else
                deductionAmountStr = "0.00"
            End If

            ' Create new anonymous object to hold the CLApplied and updated DeductionAmount
            finalDisplayLeaves.Add(New With {
                .EmployeeId = empId,
                .EmployeeName = l.GetType().GetProperty("EmployeeName").GetValue(l, Nothing),
                .EmployeeRole = l.GetType().GetProperty("EmployeeRole").GetValue(l, Nothing),
                .Initials = l.GetType().GetProperty("Initials").GetValue(l, Nothing),
                .DateRange = l.GetType().GetProperty("DateRange").GetValue(l, Nothing),
                .FromDate = fDate,
                .DaysCount = daysCountStr,
                .Reason = l.GetType().GetProperty("Reason").GetValue(l, Nothing),
                .Details = l.GetType().GetProperty("Details").GetValue(l, Nothing),
                .RequestNo = l.GetType().GetProperty("RequestNo").GetValue(l, Nothing),
                .RequestedOn = l.GetType().GetProperty("RequestedOn").GetValue(l, Nothing),
                .AvatarBgColor = l.GetType().GetProperty("AvatarBgColor").GetValue(l, Nothing),
                .AvatarTextColor = l.GetType().GetProperty("AvatarTextColor").GetValue(l, Nothing),
                .AvatarBorderColor = l.GetType().GetProperty("AvatarBorderColor").GetValue(l, Nothing),
                .Status = l.GetType().GetProperty("Status").GetValue(l, Nothing),
                .CLApplied = clAppliedStr,
                .DeductionAmount = deductionAmountStr
            })
        Next

        ' Sort again by descending date for display
        finalDisplayLeaves = finalDisplayLeaves.OrderByDescending(Function(l) l.GetType().GetProperty("FromDate").GetValue(l, Nothing)).ToList()

        ' Metrics
        Dim totalRecords = finalDisplayLeaves.Count
        Dim totalLeavesCount As Double = 0
        Dim approvedCount = 0
        
        For Each l In finalDisplayLeaves
            Dim daysCountStr = l.GetType().GetProperty("DaysCount").GetValue(l, Nothing).ToString()
            Dim daysVal As Double = 1
            If daysCountStr.Contains(" ") Then Double.TryParse(daysCountStr.Split(" "c)(0), daysVal)
            
            Dim status = l.GetType().GetProperty("Status").GetValue(l, Nothing).ToString()
            If status.Equals("Approved", StringComparison.OrdinalIgnoreCase) Then
                totalLeavesCount += daysVal
                approvedCount += 1
            End If
        Next
        
        litTotalRecords.Text = totalRecords.ToString()
        If hasStartDate AndAlso hasEndDate Then
            Dim span = (filterEnd - filterStart).Days + 1
            litDateRange.Text = If(span = 1, "1 Day", span & " Days")
            litDateRangeSub.Text = filterStart.ToString("dd MMM") & " - " & filterEnd.ToString("dd MMM yyyy")
        Else
            litDateRange.Text = "All Time"
            litDateRangeSub.Text = "-"
        End If
        
        litTotalLeaves.Text = totalLeavesCount.ToString() & If(totalLeavesCount = 1, " Day", " Days")
        litApprovedCount.Text = approvedCount.ToString()

        rptLeaveEntries.DataSource = finalDisplayLeaves
        rptLeaveEntries.DataBind()'''

new_text = re.sub(start_pattern + r'[\s\S]*?' + end_pattern, replacement, text)

with open('empLeaveLedger.aspx.vb', 'w', encoding='utf-8') as f:
    f.write(new_text)

print("Updated Leave Ledger VB to track CL")
