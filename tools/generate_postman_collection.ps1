# Builds a Postman collection (with saved examples) for the mock server.
# Run: powershell -ExecutionPolicy Bypass -File .\tools\generate_postman_collection.ps1
$ErrorActionPreference = 'Stop'

$orderCount = 14
$statuses = @('Confirmed', 'Cancelled', 'Delivered', 'Draft', 'Partially Delivered', 'Rescheduled', 'Failed To Deliver')

# Approximate route Nugegoda -> Colombo 01 as (lat, lng) pairs
$route = @(
  @(6.8649, 79.8997),
  @(6.8736, 79.8905),
  @(6.8832, 79.8780),
  @(6.8883, 79.8650),
  @(6.8944, 79.8550),
  @(6.9109, 79.8483),
  @(6.9271, 79.8450),
  @(6.9344, 79.8428)
)

$customers = @(
  @{ name = 'Mr. John Deo';       email = 'john@gmail.com';     phone = '0777678340' },
  @{ name = 'Ms. Emma Deo';       email = 'emma@gmail.com';     phone = '0771234567' },
  @{ name = 'Mr. Kamal Perera';   email = 'kamal@gmail.com';    phone = '0712345678' },
  @{ name = 'Ms. Nadeesha Silva'; email = 'nadeesha@gmail.com'; phone = '0759876543' }
)

# ---------- helpers ----------
function Get-Slug([string]$s) { $s.ToLower().Replace(' ', '-') }

function Wrap($data) { [ordered]@{ success = $true; data = $data } }

function New-Url([string]$path) {
  $clean = $path.Trim('/')
  [ordered]@{
    raw  = '{{baseUrl}}/' + $clean
    host = @('{{baseUrl}}')
    path = [object[]]($clean.Split('/'))
  }
}

function New-RequestObject($method, $path, $reqBody) {
  $req = [ordered]@{ method = $method; header = @(); url = (New-Url $path) }
  if ($null -ne $reqBody) {
    $req['header'] = @([ordered]@{ key = 'Content-Type'; value = 'application/json' })
    $req['body'] = [ordered]@{
      mode    = 'raw'
      raw     = (ConvertTo-Json -InputObject $reqBody -Depth 5)
      options = [ordered]@{ raw = [ordered]@{ language = 'json' } }
    }
  }
  $req
}

function New-ExampleResponse($method, $path, $reqBody, [int]$code, $body) {
  $text = @{ 200 = 'OK'; 201 = 'Created'; 500 = 'Internal Server Error' }[$code]
  [ordered]@{
    name                     = "$code $text"
    originalRequest          = (New-RequestObject $method $path $reqBody)
    status                   = $text
    code                     = $code
    _postman_previewlanguage = 'json'
    header                   = @([ordered]@{ key = 'Content-Type'; value = 'application/json' })
    cookie                   = @()
    body                     = (ConvertTo-Json -InputObject $body -Depth 10 -Compress)
  }
}

function New-ApiItem($name, $method, $path, $body, [int]$code = 200, $reqBody = $null, $withError = $false) {
  $responses = [System.Collections.Generic.List[object]]::new()
  $responses.Add((New-ExampleResponse $method $path $reqBody $code $body))
  if ($withError) {
    $err = [ordered]@{ success = $false; message = 'Internal server error' }
    $responses.Add((New-ExampleResponse $method $path $reqBody 500 $err))
  }
  [ordered]@{
    name     = $name
    request  = (New-RequestObject $method $path $reqBody)
    response = $responses.ToArray()
  }
}

function Get-HistorySteps([string]$status) {
  $base = @('Confirmed', 'Received to origin warehouse', 'Assigned to destination rider')
  switch ($status) {
    'Draft'               { return @('Draft') }
    'Confirmed'           { return @('Confirmed') }
    'Cancelled'           { return @('Confirmed', 'Cancelled') }
    'Delivered'           { return $base + 'Delivered' }
    'Partially Delivered' { return $base + 'Partially delivered' }
    'Rescheduled'         { return $base + 'Rescheduled' }
    default               { return $base + 'Failed to deliver' }
  }
}

# ---------- folders ----------
$dashboard = [System.Collections.Generic.List[object]]::new()
$ordersF   = [System.Collections.Generic.List[object]]::new()
$detailsF  = [System.Collections.Generic.List[object]]::new()
$historyF  = [System.Collections.Generic.List[object]]::new()
$invoicesF = [System.Collections.Generic.List[object]]::new()
$remarksF  = [System.Collections.Generic.List[object]]::new()
$trackingF = [System.Collections.Generic.List[object]]::new()
$statusF   = [System.Collections.Generic.List[object]]::new()

# ---------- dashboard ----------
$dashboard.Add((New-ApiItem 'Dashboard stats' 'GET' '/stats' (Wrap ([ordered]@{
  ordersCount = 3100; deliveryCharge = 4800; invoiceValue = 234100
  pendingInvoice = 122300; paidInvoice = 678700; approvedInvoice = 101100
})) -withError $true))

$statusStats = @(
  [ordered]@{ name = 'Pickup Rider Assigned'; orderCount = 76;  deliveryCharge = 50371.50;  ratio = 67 },
  [ordered]@{ name = 'Picked Up';             orderCount = 54;  deliveryCharge = 32100.00;  ratio = 48 },
  [ordered]@{ name = 'Confirmed';             orderCount = 120; deliveryCharge = 80250.75;  ratio = 82 },
  [ordered]@{ name = 'Cancelled';             orderCount = 12;  deliveryCharge = 6400.00;   ratio = 9 },
  [ordered]@{ name = 'Delivered';             orderCount = 310; deliveryCharge = 190800.25; ratio = 91 },
  [ordered]@{ name = 'Partially Delivered';   orderCount = 18;  deliveryCharge = 9800.00;   ratio = 15 },
  [ordered]@{ name = 'Returned';              orderCount = 21;  deliveryCharge = 11200.00;  ratio = 17 },
  [ordered]@{ name = 'Rescheduled';           orderCount = 9;   deliveryCharge = 4300.00;   ratio = 7 }
)
$dashboard.Add((New-ApiItem 'Status statistics' 'GET' '/status-stats' (Wrap $statusStats)))

# ---------- orders list ----------
$counts = @(
  [ordered]@{ label = 'All Orders';          count = 3100 },
  [ordered]@{ label = 'Draft';               count = 3100 },
  [ordered]@{ label = 'Confirmed';           count = 234100 },
  [ordered]@{ label = 'Cancelled';           count = 122300 },
  [ordered]@{ label = 'Delivered';           count = 678700 },
  [ordered]@{ label = 'Partially Delivered'; count = 101100 },
  [ordered]@{ label = 'Rescheduled';         count = 678700 },
  [ordered]@{ label = 'Failed To Deliver';   count = 101100 }
)
$ordersF.Add((New-ApiItem 'Order counts by status' 'GET' '/orders/counts' (Wrap $counts)))

$orders = @(foreach ($n in 0..($orderCount - 1)) {
  [ordered]@{
    orderNumber = ('CFC' + (60300 + $n).ToString().PadLeft(7, '0'))
    status      = $statuses[$n % $statuses.Count]
  }
})

$ordersF.Add((New-ApiItem 'Orders - All' 'GET' '/orders/by-status/all' (Wrap $orders)))
foreach ($s in $statuses) {
  $filtered = @($orders | Where-Object { $_.status -eq $s })
  $ordersF.Add((New-ApiItem "Orders - $s" 'GET' ('/orders/by-status/' + (Get-Slug $s)) (Wrap $filtered)))
}

# ---------- per-order endpoints ----------
for ($i = 0; $i -lt $orders.Count; $i++) {
  $o = $orders[$i]
  $num = $o.orderNumber
  $cod = 250 + 50 * ($i % 5)
  $codText = $cod.ToString('0.00', [cultureinfo]::InvariantCulture)
  $createdAt = ([datetime]::new(2023, 6, 2, 14, 49, 0)).AddDays($i)
  $cust = $customers[$i % $customers.Count]

  # details
  $details = [ordered]@{
    orderNumber = $num; cod = $cod; weightKg = (1 + ($i % 3)); createdAt = $createdAt.ToString('s')
    merchantName = 'Iphone Store'; merchantCode = 'MC-0002'
    pickupAddress = '280, Duplication Road, Colombo'; originCity = 'Nugegoda'; originWarehouse = 'Trans Express'
    customerName = $cust.name; customerCity = 'Nugegoda'; customerEmail = $cust.email; customerPhone = $cust.phone
    destinationCity = 'Colombo 01'; destinationWarehouse = 'Trans Express'
  }
  $detailsF.Add((New-ApiItem "Order details $num" 'GET' "/orders/$num" (Wrap $details)))

  # history (newest first)
  $steps = @(Get-HistorySteps $o.status)
  [array]::Reverse($steps)
  $history = @(foreach ($step in $steps) {
    [ordered]@{
      status = $step
      description = "Collected COD Rs. ${codText}. Rider: Test 09 Rider"
      userName = 'Demo Admin'; userRole = 'Super Admin'
    }
  })
  $historyF.Add((New-ApiItem "Order history $num" 'GET' "/orders/$num/history" (Wrap $history)))

  # invoices (none for Draft / Cancelled, to test the empty state)
  $invoices = @(if ($o.status -in @('Draft', 'Cancelled')) { @() } else {
    foreach ($inv in @('Approved', 'Deposited', 'Pending')) {
      [ordered]@{ status = $inv; amount = ('LKR ' + (804 + 10 * $i)); userName = 'Demo Admin'; userRole = 'Super Admin' }
    }
  })
  $invoicesF.Add((New-ApiItem "Invoice history $num" 'GET' "/orders/$num/invoices" (Wrap $invoices)))

  # remarks (GET + POST)
  $remarks = @(
    [ordered]@{ remarkedBy = 'Mr. John Deo'; remark = 'Stock sold out'; tags = @();        date = '2023-06-08T20:28:00'; readBy = 1 },
    [ordered]@{ remarkedBy = 'Mr. Emma Deo'; remark = 'Stock sold out'; tags = @();        date = '2023-06-04T20:28:00'; readBy = 2 },
    [ordered]@{ remarkedBy = 'Mr. John Deo'; remark = 'Stock sold out'; tags = @('Stock'); date = '2023-06-11T20:28:00'; readBy = 2 }
  )
  $remarksF.Add((New-ApiItem "Get remarks $num" 'GET' "/orders/$num/remarks" (Wrap $remarks)))

  $created = [ordered]@{ remarkedBy = 'Merchant'; remark = 'Stock sold out'; tags = @(); date = '2023-06-12T10:00:00'; readBy = 0 }
  $remarksF.Add((New-ApiItem "Add remark $num" 'POST' "/orders/$num/remarks" (Wrap $created) -code 201 -reqBody ([ordered]@{ remark = 'Stock sold out'; tags = @() })))

  # tracking: current position depends on status
  $progress = switch ($o.status) {
    'Draft'               { 0 }
    'Confirmed'           { 0 }
    'Cancelled'           { 2 }
    'Delivered'           { 7 }
    'Partially Delivered' { 6 }
    'Rescheduled'         { 4 }
    default               { 5 }
  }
  $waypoints = @(foreach ($p in $route) { [ordered]@{ lat = $p[0]; lng = $p[1] } })
  $tracking = [ordered]@{
    orderNumber       = $num
    status            = $o.status
    estimatedDelivery = $createdAt.AddDays(3).ToString('s')
    origin            = [ordered]@{ name = 'Nugegoda';   lat = $route[0][0];  lng = $route[0][1] }
    destination       = [ordered]@{ name = 'Colombo 01'; lat = $route[-1][0]; lng = $route[-1][1] }
    current           = [ordered]@{ lat = $route[$progress][0]; lng = $route[$progress][1]; updatedAt = $createdAt.AddDays(1).ToString('s') }
    waypoints         = $waypoints
  }
  $trackingF.Add((New-ApiItem "Tracking $num" 'GET' "/orders/$num/tracking" (Wrap $tracking)))

  # status update
  $updated = [ordered]@{ orderNumber = $num; status = 'Delivered'; updatedAt = '2023-06-12T10:00:00' }
  $statusF.Add((New-ApiItem "Update status $num" 'PUT' "/orders/$num/status" (Wrap $updated) -reqBody ([ordered]@{ status = 'Delivered' })))
}

# ---------- assemble ----------
$collection = [ordered]@{
  info = [ordered]@{
    name        = 'Parallax Orders API (Mock)'
    description = 'Mock backend for the Parallax Flutter assignment. Responses use { success, data }.'
    schema      = 'https://schema.getpostman.com/json/collection/v2.1.0/collection.json'
  }
  item = @(
    [ordered]@{ name = 'Dashboard';       item = $dashboard.ToArray() },
    [ordered]@{ name = 'Orders';          item = $ordersF.ToArray() },
    [ordered]@{ name = 'Order details';   item = $detailsF.ToArray() },
    [ordered]@{ name = 'Order history';   item = $historyF.ToArray() },
    [ordered]@{ name = 'Invoice history'; item = $invoicesF.ToArray() },
    [ordered]@{ name = 'Remarks';         item = $remarksF.ToArray() },
    [ordered]@{ name = 'Tracking';        item = $trackingF.ToArray() },
    [ordered]@{ name = 'Status update';   item = $statusF.ToArray() }
  )
  variable = @([ordered]@{ key = 'baseUrl'; value = 'https://YOUR-MOCK-ID.mock.pstmn.io' })
}

$outDir = Join-Path $PWD 'tools/postman'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$outFile = Join-Path $outDir 'parallax-orders.postman_collection.json'
$json = ConvertTo-Json -InputObject $collection -Depth 20 -Compress
[System.IO.File]::WriteAllText($outFile, $json, (New-Object System.Text.UTF8Encoding($false)))

$total = $dashboard.Count + $ordersF.Count + $detailsF.Count + $historyF.Count + $invoicesF.Count + $remarksF.Count + $trackingF.Count + $statusF.Count
Write-Host "Created $outFile with $total requests."