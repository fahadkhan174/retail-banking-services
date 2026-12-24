Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$maven = @(
  'org.springframework.boot:spring-boot-starter-parent', 'org.springframework.cloud:spring-cloud-dependencies',
  'org.springframework.cloud:spring-cloud-starter-gateway-server-webmvc', 'org.projectlombok:lombok',
  'com.google.errorprone:error_prone_core', 'com.uber.nullaway:nullaway',
  'org.openapitools:openapi-generator-maven-plugin', 'org.springdoc:springdoc-openapi-starter-webmvc-ui',
  'io.github.resilience4j:resilience4j-spring-boot3', 'org.testcontainers:testcontainers',
  'org.jacoco:jacoco-maven-plugin', 'org.junit:junit-bom', 'com.diffplug.spotless:spotless-maven-plugin',
  'com.tngtech.archunit:archunit-junit5')
$npm    = 'vite', 'typescript', 'react', 'tailwindcss', 'orval'
$images = 'library/postgres:17', 'library/redis:7.4', 'apache/kafka:4.4.0',           # 4.4.0 = the Kafka that Boot 4.2.0 manages
          'prom/prometheus:v3.16.0', 'jaegertracing/jaeger:2.23.0',
          'provectuslabs/kafka-ui:v0.7.2', 'kafbat/kafka-ui:v1.5.1',                  # the second is the fallback if 0.7.2 cannot talk to Kafka 4.4 (lesson 10)
          'library/eclipse-temurin:25-jre-noble', 'library/maven:3.9.11-eclipse-temurin-25', 'library/node:24-alpine'   # base images of lesson 58

function Show($kind, $name, $value) { Write-Host ('  {0,-6} {1,-64} {2}' -f $kind, $name, $value) }

Write-Host 'Maven Central (newest GA):'
foreach ($ga in $maven) {
    $g, $a = $ga -split ':'
    $url = "https://repo.maven.apache.org/maven2/$($g -replace '\.', '/')/$a/maven-metadata.xml"
    try {
        $xml = [xml](Invoke-WebRequest -Uri $url -TimeoutSec 20).Content
        # Keep GA only. Pad each part so odd versions (0.7.5.201505241946) still sort.
        $ver = @($xml.metadata.versioning.versions.version) | Where-Object { $_ -match '^\d+(\.\d+)*(\.Final)?$' } |
            Sort-Object { (($_ -replace '\.Final$', '') -split '\.' | ForEach-Object { $_.PadLeft(14, '0') }) -join '.' } |
            Select-Object -Last 1
        Show 'maven' $ga $ver
    } catch { Show 'maven' $ga 'NOT FOUND' }
}
Write-Host 'npm (latest):'
foreach ($p in $npm) {
    try { Show 'npm' $p (Invoke-RestMethod "https://registry.npmjs.org/$p/latest" -TimeoutSec 20).version }
    catch { Show 'npm' $p 'NOT FOUND' }
}
Write-Host 'Images (tag exists?):'
foreach ($img in $images) {
    $repo, $tag = $img -split ':'
    try { $null = Invoke-RestMethod "https://hub.docker.com/v2/repositories/$repo/tags/$tag" -TimeoutSec 20; Show 'image' $img 'exists' }
    catch { Show 'image' $img 'NOT FOUND' }
}
try {
    $k = Invoke-RestMethod 'https://quay.io/api/v1/repository/keycloak/keycloak/tag/?limit=100&onlyActiveTags=true' -TimeoutSec 20
    $n = $k.tags.name | Where-Object { $_ -match '^\d+\.\d+\.\d+$' } | Sort-Object { [version]$_ } -Descending | Select-Object -First 1
    Show 'image' 'quay.io/keycloak/keycloak (newest x.y.z)' $n
} catch { Show 'image' 'quay.io/keycloak/keycloak' 'NOT FOUND' }
