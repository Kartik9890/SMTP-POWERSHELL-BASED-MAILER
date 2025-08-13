# Set variables
$url = "https://uatccps.canarabank.in/iCashProGUI/?csrt=10592835138369688281#!/login"
$smtpServer = "smtp.office365.com"
$smtpPort = 587
$from = "kartik.hande@aurionpro.com"
$to = "kartik.hande@aurionpro.com","sandip.patil@aurionpro.com","alokkumar2@canarabank.com","subhendu.parida@aurionpro.com"
$appPassword = "fcnbgyvnxcqxcgyw"
$logFile = "C:\Scripts\UATMonitor\url_monitor_log.txt"
$logFolder = [System.IO.Path]::GetDirectoryName($logFile)

# Ensure log folder exists
if (!(Test-Path -Path $logFolder)) {
    New-Item -ItemType Directory -Path $logFolder -Force | Out-Null
}

# Get current timestamp
$now = Get-Date
$date = $now.ToString("dd MMM yy")
$time = $now.ToString("HH:mmtt")

# Check for delayed run (scheduled at 09:00 AM)
$scheduledTime = Get-Date -Hour 9 -Minute 0 -Second 0
if ($now -gt $scheduledTime.AddMinutes(10)) {
    Add-Content -Path $logFile -Value "$date $time - ⚠ Delayed run detected. Scheduled at 09:00 AM."
}

# Initialize status
$status = ""
$statusMessage = ""

# Try to access the URL
try {
    $response = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 30
    $status = "Success"
    $statusMessage = "Public UAT url is up and accessible. (Date : $date Time : $time)"
} catch {
    $status = "Failure"
    $statusMessage = "Public UAT url is not accessible. (Date : $date Time : $time)"
    Add-Content -Path $logFile -Value "$date $time - $statusMessage - URL Check Failed"
}

# Compose email body
$body = @"

**TESTING**

Dear Sir/Madam,

$statusMessage

Note : This is with respect to the monitoring status of public UAT URL.

This is an automated mail.
"@

# Try sending email
try {
    Send-MailMessage -From $from -To $to -Subject "Public UAT URL Monitoring Status - $status" `
        -Body $body -SmtpServer $smtpServer -Port $smtpPort -UseSsl `
        -Credential (New-Object PSCredential($from, (ConvertTo-SecureString $appPassword -AsPlainText -Force)))
    Write-Host "✅ Email sent for $status"
} catch {
    $errorMessage = $_.Exception.Message
    if ($errorMessage -match "5\.7\.139|authentication|535") {
        Write-Host "❌ Email sending failed due to authentication error (likely wrong password)"
        Add-Content -Path $logFile -Value "$date $time - [AUTH ERROR] Authentication failed while sending email"
    } else {
        Write-Host "❌ Email sending failed: $errorMessage"
        Add-Content -Path $logFile -Value "$date $time - General email send failure: $errorMessage"
    }
}

# Always log final status
Add-Content -Path $logFile -Value "$date $time - Monitoring completed with status: $status"
