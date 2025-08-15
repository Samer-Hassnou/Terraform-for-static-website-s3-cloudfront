# Terraform: Statische Website auf AWS (S3 + CloudFront + ACM + Route53)

## Überblick

Dieses Terraform-Projekt automatisiert die Bereitstellung einer sicheren **statischen Website** auf AWS mit:

* **Amazon S3** – Privater Bucket zum Speichern der Website-Dateien.
* **Amazon CloudFront** – CDN zur globalen Auslieferung über HTTPS.
* **AWS ACM** – SSL/TLS-Zertifikat mit DNS-Validierung.
* **Amazon Route53** – DNS-Einträge zur Verbindung der Domain mit CloudFront.

Die Website-Dateien werden in einem **privaten S3-Bucket** gespeichert, auf den nur CloudFront über **Origin Access Control (OAC)** zugreifen kann. Besucher greifen ausschließlich über HTTPS auf die Website zu.

---

## Voraussetzungen

Vor der Nutzung dieser Terraform-Konfiguration benötigen Sie:

1. **Terraform** Version 1.6.0 oder neuer.
2. **AWS CLI** mit konfigurierten Zugangsdaten und Berechtigungen für:

   * S3
   * CloudFront
   * ACM
   * Route53
3. Eine **öffentliche Hosted Zone** in Route53 für Ihre Domain.
4. Ihre Domain muss registriert sein und auf Route53 verweisen.

---

## Verwendung

### 1. Repository klonen

```bash
git clone https://github.com/your-username/terraform-s3-cloudfront.git
cd terraform-s3-cloudfront
```

### 2. Terraform initialisieren

```bash
terraform init
```

### 3. Konfiguration anwenden

Ersetzen Sie `example.com` und passen Sie ggf. die Region an:

```bash
terraform apply -auto-approve \
  -var "domain_name=example.com" \
  -var "region=eu-west-1"
```

---

## Was erstellt diese Konfiguration?

1. **ACM-Zertifikat** in `us-east-1` mit DNS-Validierung über Route53.
2. **Privater S3-Bucket** mit:

   * Aktivierter Versionierung
   * Blockiertem öffentlichem Zugriff
3. **CloudFront-Distribution** mit:

   * OAC (Origin Access Control) für S3
   * Erzwingung von HTTPS-Weiterleitungen
4. **Route53-DNS-Einträge**:

   * Apex (`example.com`) A & AAAA Alias zu CloudFront
   * Optionaler `www.example.com` Eintrag
5. **Beispiel-`index.html`** für sofortigen Test.

---

## Ausgaben

Nach der Anwendung zeigt Terraform Folgendes an:

* `bucket_name` – Name des S3-Buckets
* `cloudfront_domain` – Temporäre CloudFront-Domain (vor vollständiger DNS/SSL-Propagation nutzbar)
* `site_url` – Endgültige Website-URL

---

## Hinweise

* **Das ACM-Zertifikat für CloudFront muss in der Region `us-east-1` erstellt werden** (AWS-Anforderung).
* Die DNS-Propagation kann einige Minuten dauern.
* Wenn `create_www_record` deaktiviert ist, wird nur die Hauptdomain konfiguriert.

---

## Ressourcen löschen

Um alle erstellten Ressourcen zu entfernen:

```bash
terraform destroy -auto-approve
```

---

## Lizenz

MIT-Lizenz – freie Nutzung und Anpassung erlaubt.

 