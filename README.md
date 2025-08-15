 
# Personal Portfolio Website + Terraform Static Site Hosting

This project contains two main parts:

1. **Personal Portfolio Website** – A static portfolio website to showcase the skills, experience, and certifications of a developer or cloud engineer.
2. **Terraform Infrastructure** – A ready-to-use Terraform configuration (`terraform-static-site/`) that deploys the portfolio website securely on AWS using **S3**, **CloudFront**, **ACM**, and **Route53**.

---

##   Personal Portfolio Website

### Key Features

* **Clean and Modern Design:** A simple, content-focused design for an excellent user experience.
* **Fully Responsive:** Adapts to desktop, tablet, and mobile devices.
* **Multi-Language Support:** Arabic, English, and German with automatic text direction switching (RTL/LTR).
* **Interactive Sections:** Organized sections for Certificates, Experience, Education, and Projects with an accordion layout.
* **High-Quality Assets:** `.webp` images for performance and high-quality icons.
* **3D Animation:** Interactive rotating cube in the header.

---

### Technologies Used

* **HTML5** – Page structure and content.
* **CSS3** – Styling and design (with Custom Properties for theming).
* **JavaScript** – Language switching and animations.

---

### Project Structure

```

.
├── css/
├── images/
├── js/
├── pdf/
├── index.html
├── README.md
└── terraform-static-site/   # Terraform deployment files

````

---

### How to Run Locally

This is a static website — just open `index.html` in your browser.

---

### Customization

#### Changing Colors
Edit `css/themes.css` variables:

```css
:root {
  --primary-color: #00FF00;
  --secondary-color: #88FF88;
}
````

#### Updating Content

Edit `index.html` or the language files in `js/`.

#### Adding a New Language

1. Create a new file in `js/` (e.g., `fr.js`).
2. Copy an existing translation and translate it.
3. Add a language button in `index.html`.
4. Add the new script in `<head>`.

---

##   Terraform Static Site Deployment

The folder **`terraform-static-site/`** contains the Terraform code to deploy this portfolio as a secure static site on AWS.

### Requirements

* **Terraform** ≥ 1.6.0
* **AWS CLI** with credentials configured
* **Route53** hosted zone for your domain
* Domain name pointing to Route53

### Deployment Steps

1. Go to the Terraform folder:

```bash
cd terraform-static-site
```

2. Initialize Terraform:

```bash
terraform init
```

3. Apply the configuration:

```bash
terraform apply -auto-approve \
  -var "domain_name=example.com" \
  -var "region=eu-west-1"
```

### What it Creates

* **Private S3 bucket** for hosting files
* **ACM SSL certificate** in `us-east-1` with DNS validation
* **CloudFront distribution** with HTTPS
* **Route53 DNS records** (A/AAAA) pointing to CloudFront
* Optional `www` alias

### Outputs

After deployment, Terraform will show:

* `bucket_name` – S3 bucket name
* `cloudfront_domain` – Temporary CloudFront URL
* `site_url` – Final HTTPS URL

### Cleanup

To remove all resources:

```bash
terraform destroy -auto-approve
```

---

##   License

MIT – free to use and modify.

```
 