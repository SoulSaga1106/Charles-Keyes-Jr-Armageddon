 CloudFront Invalidation as a Controlled Operation

## Part A — Break Glass Invalidation Procedure (CLI)

### A1) Create an invalidation (single path)
Used targeted invalidation for only the stale HTML entrypoint:

```
MSYS_NO_PATHCONV=1 aws cloudfront create-invalidation \
  --distribution-id ESUQF2P1DCH62 \
  --paths "/static/index.html"
```

result:

```
{
    "Location": "https://cloudfront.amazonaws.com/2020-05-31/distribution/ESUQF2P1DCH62/invalidation/IDA99EXC51EHDA4PIJKRMCC2VC",
    "Invalidation": {
        "Id": "IDA99EXC51EHDA4PIJKRMCC2VC",
        "Status": "InProgress",
        "CreateTime": "2026-03-07T13:49:37.105000+00:00",
        "InvalidationBatch": {
            "Paths": {
                "Quantity": 1,
                "Items": [
                    "/static/index.html"
                ]
            },
            "CallerReference": "cli-1772891376-925630"
        }
    }
}
```

Interpretation:

- only `/static/index.html` was invalidated
    
- this followed the “smallest blast radius” rule
    
- `MSYS_NO_PATHCONV=1` was needed because Git Bash was rewriting the path


### A2) Create an invalidation (wildcard path)

Wildcard invalidation command:
```
MSYS_NO_PATHCONV=1 aws cloudfront create-invalidation \
  --distribution-id ESUQF2P1DCH62 \
  --paths "/static/*"
```

Operational note:

- wildcards are allowed if they end with `*`
    
- wildcard invalidation is broader than single-path invalidation
    
- for this lab, the correct break-glass choice was `/static/index.html`, not `/static/*`

### A3) Track invalidation completion

Used the invalidation ID to confirm completion:

```
aws cloudfront get-invalidation \
  --distribution-id ESUQF2P1DCH62 \
  --id IDA99EXC51EHDA4PIJKRMCC2VC
```

result:

```
{
    "Invalidation": {
        "Id": "IDA99EXC51EHDA4PIJKRMCC2VC",
        "Status": "Completed",
        "CreateTime": "2026-03-07T13:49:37.105000+00:00",
        "InvalidationBatch": {
            "Paths": {
                "Quantity": 1,
                "Items": [
                    "/static/index.html"
                ]
            },
            "CallerReference": "cli-1772891376-925630"
        }
    }
}
```

Interpretation:

- the targeted invalidation completed successfully
    
- CloudFront was ready to fetch a fresh copy of `/static/index.html`


## Part B — Correctness Proof

### B1) Before invalidation: prove object is cached

Before targeted invalidation, `/static/index.html` was requested twice and showed cached/revalidated behavior.

Commands used:
```
curl -i https://keyesopendoors.com/static/index.html | sed -n '1,30p'
curl -i https://keyesopendoors.com/static/index.html | sed -n '1,30p'
```

output:
```
HTTP/1.1 200 OK
Content-Type: text/html; charset=utf-8
Content-Length: 244
Connection: keep-alive
Server: Werkzeug/2.2.3 Python/3.7.16
Content-Disposition: inline; filename=index.html
Last-Modified: Sat, 07 Mar 2026 13:01:15 GMT
Date: Sat, 07 Mar 2026 13:22:01 GMT
Cache-Control: public, max-age=86400, immutable
ETag: "1772888475.5720277-244-2719222531"
X-Cache: RefreshHit from cloudfront
Via: 1.1 4ceb2989b2985c33abee5da8ac0ecbcc.cloudfront.net (CloudFront)

<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Lab 2B Honors+ Index v1</title>
</head>
<body>
  <h1>Lab 2B Honors+ Index v1</h1>
  <p>CloudFront invalidation test page.</p>
  <p>Version marker: v1</p>
</body>
</html>

HTTP/1.1 200 OK
Content-Type: text/html; charset=utf-8
Content-Length: 244
Connection: keep-alive
Server: Werkzeug/2.2.3 Python/3.7.16
Content-Disposition: inline; filename=index.html
Last-Modified: Sat, 07 Mar 2026 13:01:15 GMT
Date: Sat, 07 Mar 2026 13:22:09 GMT
Cache-Control: public, max-age=86400, immutable
ETag: "1772888475.5720277-244-2719222531"
X-Cache: RefreshHit from cloudfront
Via: 1.1 f300b5f0c0ff51593fb31953294424c0.cloudfront.net (CloudFront)

<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Lab 2B Honors+ Index v1</title>
</head>
<body>
  <h1>Lab 2B Honors+ Index v1</h1>
  <p>CloudFront invalidation test page.</p>
  <p>Version marker: v1</p>
</body>
</html>
```

Interpretation:

- `/static/index.html` was cached before invalidation
    
- `Cache-Control: public, max-age=86400, immutable` confirmed the static caching behavior
    
- `X-Cache: RefreshHit from cloudfront` showed CloudFront was reusing/revalidating the cached object
    
- the body still showed the old `v1` entrypoint

### B2) Deploy change (simulate)

The origin file was updated from `v1` to `v2`.

Before:

```
<title>Lab 2B Index v1</title>
<h1>Lab 2B Index v1</h1>
<p>Version marker: v1</p>
<script src="/static/app.9f3c1c7.js"></script>
```

After:

```
<title>Lab 2B Index v2</title>
<h1>Lab 2B Index v2</h1>
<p>Version marker: v2</p>
<script src="/static/app.4b8e2aa.js"></script>
```

Interpretation:

- this simulated a stale entrypoint after deployment
    
- the HTML entrypoint changed
    
- the referenced asset filename also changed to a new versioned asset

### B3) After invalidation: prove cache refresh

After invalidating only `/static/index.html`, the file was requested again.

Command:
```
curl -i https://keyesopendoors.com/static/index.html | sed -n '1,30p'
```

Observed first response after invalidation:

```
HTTP/1.1 200 OK
Content-Type: text/html; charset=utf-8
Content-Length: 244
Connection: keep-alive
Date: Sat, 07 Mar 2026 13:51:25 GMT
ETag: "1772891203.7420576-244-2719222531"
Server: Werkzeug/2.2.3 Python/3.7.16
Content-Disposition: inline; filename=index.html
Last-Modified: Sat, 07 Mar 2026 13:46:43 GMT
Cache-Control: public, max-age=86400, immutable
X-Cache: Miss from cloudfront
Via: 1.1 1f8f39239caa9483a95872353afdef00.cloudfront.net (CloudFront)

<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Lab 2B Honors+ Index v2</title>
</head>
<body>
  <h1>Lab 2B Honors+ Index v2</h1>
  <p>CloudFront invalidation test page.</p>
  <p>Version marker: v2</p>
</body>
</html>
```

Observed second response after invalidation:

```
HTTP/1.1 200 OK
Content-Type: text/html; charset=utf-8
Content-Length: 244
Connection: keep-alive
Server: Werkzeug/2.2.3 Python/3.7.16
Content-Disposition: inline; filename=index.html
Last-Modified: Sat, 07 Mar 2026 13:46:43 GMT
Date: Sat, 07 Mar 2026 13:51:47 GMT
Cache-Control: public, max-age=86400, immutable
ETag: "1772891203.7420576-244-2719222531"
X-Cache: RefreshHit from cloudfront
Via: 1.1 2c547accf8ccad9698aef4c1dc4ac0d2.cloudfront.net (CloudFront)

<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Lab 2B Honors+ Index v2</title>
</head>
<body>
  <h1>Lab 2B Honors+ Index v2</h1>
  <p>CloudFront invalidation test page.</p>
  <p>Version marker: v2</p>
</body>
</html>
```

Interpretation:

- the first request after invalidation was a fresh fetch (`Miss from cloudfront`)
    
- the entrypoint changed from `v1` to `v2`
    
- the second request showed cached/revalidated behavior again (`RefreshHit from cloudfront`)
    
- this proved the targeted invalidation refreshed the stale entrypoint correctly 

## Part C — Terraform Framework

### Option 1 (Recommended): Keep invalidations as manual runbook ops

This is the option used in this lab.

Why:

- invalidations were run manually from the AWS CLI
    
- Terraform was used to deploy the EC2/application changes
    
- invalidation was treated as an operational action, not an automatic side effect of every apply
    

This matches the preferred pattern:

- normal deployment changes should rely on versioned assets
    
- invalidation should be used only when needed for specific stale objects
    

### Option 2 (Advanced/Optional): “Terraform action” invalidation

Not used in this lab.

Reason:

- invalidation as a Terraform action was not needed
    
- keeping it manual is cleaner and avoids training the habit of invalidating on every apply

## Part D — Incident Scenario

### Scenario

Users kept receiving old `index.html` which still referenced old hashed assets. Static asset caching itself was working, but the HTML entrypoint was stale.

### Required Response

#### 1) Confirm caching

Confirmed by observing:

- `Cache-Control: public, max-age=86400, immutable`
    
- `X-Cache: RefreshHit from cloudfront`
    
- old body content still showing `v1`


#### 2) Explain why versioning is preferred but why entrypoint sometimes needs invalidation

Versioning is preferred for static assets because a new filename creates a brand new cache object, so the asset can be deployed without invalidation. However, `index.html` often keeps the same filename while changing its content to point to new asset names, so it can remain stale in CloudFront even after deployment. In that case, the entrypoint may need a targeted invalidation.

#### 3) Invalidate `/static/index.html` only

Used:
```
MSYS_NO_PATHCONV=1 aws cloudfront create-invalidation \  
--distribution-id ESUQF2P1DCH62 \  
--paths "/static/index.html"
```

#### 4) Verify new content served

Verified that the post-invalidation response served `v2` content and referenced the updated asset.

#### 5) Short incident note

Users were receiving stale `/static/index.html` after deployment even though the new versioned assets were available at new filenames. I confirmed the HTML entry point was cached, then invalidated only `/static/index.html` instead of `/*` to keep the blast radius small. After invalidation completed, CloudFront fetched the updated `v2` HTML that pointed to the new asset `app.4b8e2aa.js`, and users received the correct new content. This showed that versioned assets usually do not need invalidation, but the HTML entry point may still need a targeted refresh.

## Part E — Smart Upgrade

### E1) Explain when not to invalidate

If the only changed files are versioned assets such as:

- `/static/app.9f3c1c7.js`
    
- `/static/app.4b8e2aa.js`
    

then invalidation is unnecessary.

Why:

- the filename changed
    
- CloudFront treats the new asset as a new object
    
- users can receive the new asset as soon as the HTML references the new filename
    

Evidence from this lab:
- `/static/app.9f3c1c7.js` loaded successfully in the first deployment
    
- `/static/app.4b8e2aa.js` loaded successfully in the second deployment
    
- the asset itself did not require invalidation
    

Observed second versioned asset response:

```
HTTP/1.1 200 OK
Content-Type: application/javascript; charset=utf-8
Content-Length: 32
Connection: keep-alive
Date: Sat, 07 Mar 2026 14:39:43 GMT
ETag: "1772894268.3858404-32-3405515689"
Server: Werkzeug/2.2.3 Python/3.7.16
Content-Disposition: inline; filename=app.4b8e2aa.js
Last-Modified: Sat, 07 Mar 2026 14:37:48 GMT
Cache-Control: public, max-age=86400, immutable
X-Cache: Miss from cloudfront

console.log("Lab 2B asset v2");
```

Interpretation:

- the new versioned asset existed by its new name
    
- it loaded without invalidating the asset path

### E2) Create “invalidation budget”

Proposed invalidation budget:

- monthly invalidation path budget: `200`
    
- wildcard usage allowed only for documented break-glass cases
    
- `/*` requires explicit approval and written justification
    

Suggested wildcard conditions:

- security incident
    
- corrupted cached content
    
- legal takedown
    
- catastrophic cache misconfiguration

Approval workflow for `/*`:

1. confirm a targeted invalidation will not solve the problem
    
2. document the business/technical impact
    
3. get instructor/team lead approval
    
4. run the wildcard invalidation
    
5. record the invalidation ID and reason


## Student Submission (Honors+)

### 1) CLI command used + invalidation ID

Command used:

```
MSYS_NO_PATHCONV=1 aws cloudfront create-invalidation \  
--distribution-id ESUQF2P1DCH62 \  
--paths "/static/index.html"
```

Invalidation ID:
IDA99EXC51EHDA4PIJKRMCC2VC

### 2) Proof of cache before + after

Before invalidation:

- `X-Cache: RefreshHit from cloudfront`
    
- body showed `v1`
    

After invalidation:

- first request: `X-Cache: Miss from cloudfront`
    
- second request: `X-Cache: RefreshHit from cloudfront`
    
- body showed `v2`
    

This proved:

- the object was cached before
    
- the stale object was refreshed after targeted invalidation

### 3) Policy

We invalidate only for break-glass cases such as stale entrypoints, corrupted cached content, security incidents, legal takedowns, or severe cache misconfiguration. For normal deployments, we prefer versioning static assets with new filenames because versioning avoids invalidation entirely and is operationally safer. The `/*` invalidation is restricted because it clears the entire distribution cache, increases origin load, and creates unnecessary risk when a targeted invalidation such as `/static/index.html` would solve the problem with a much smaller blast radius.

## Final Result

The Honors+ invalidation workflow worked correctly:

- `/static/index.html` was cached with `v1`
    
- the first versioned asset `/static/app.9f3c1c7.js` was deployed successfully
    
- the second deployment changed `index.html` to `v2` and pointed it to `/static/app.4b8e2aa.js`
    
- the new versioned asset `/static/app.4b8e2aa.js` loaded successfully without requiring invalidation
    
- only `/static/index.html` was invalidated
    
- invalidation completed successfully
    
- CloudFront fetched and served the new `v2` content
    
- the refreshed object then returned cached/revalidated behavior again