# تيرافورم: موقع ثابت على AWS (S3 + CloudFront + ACM + Route53)

##  نظرة عامة
يقوم هذا المشروع باستخدام **Terraform** بأتمتة نشر موقع ثابت (Static Website) آمن على AWS باستخدام:

- **Amazon S3** – لتخزين ملفات الموقع في حاوية خاصة (Private).
- **Amazon CloudFront** – شبكة توزيع المحتوى (CDN) لتسليم الموقع عالميًا عبر HTTPS.
- **AWS ACM** – شهادة SSL/TLS مع التحقق عبر DNS.
- **Amazon Route53** – سجلات DNS لربط النطاق بـ CloudFront.

ملفات الموقع محفوظة في **S3 خاص**، ولا يمكن الوصول إليها إلا عبر CloudFront من خلال **Origin Access Control (OAC)**، مع فرض الاتصال عبر HTTPS دائمًا.

---

##  المتطلبات
قبل استخدام هذا المشروع، تحتاج إلى:

1. **Terraform** الإصدار 1.6.0 أو أحدث.
2. **AWS CLI** مُعدّ مع بيانات دخول تتيح صلاحيات لـ:
   - S3
   - CloudFront
   - ACM
   - Route53
3. وجود **Public Hosted Zone** لنطاقك في Route53.
4. أن يكون اسم النطاق مسجلاً وموجّهًا إلى Route53.

---

##  طريقة الاستخدام

### 1. استنساخ المشروع
```bash
git clone https://github.com/your-username/terraform-s3-cloudfront.git
cd terraform-s3-cloudfront
````

### 2. تهيئة Terraform

```bash
terraform init
```

### 3. تنفيذ الإنشاء

استبدل `example.com` وغيّر المنطقة إذا لزم:

```bash
terraform apply -auto-approve \
  -var "domain_name=example.com" \
  -var "region=eu-west-1"
```

---

##  ما الذي يقوم بإنشائه هذا الكود

1. **شهادة ACM** في `us-east-1` مع تحقق DNS عبر Route53.
2. **حاوية S3 خاصة** مع:

   * تفعيل النسخ (Versioning)
   * منع الوصول العام
3. **توزيع CloudFront** مع:

   * OAC (Origin Access Control) للاتصال بـ S3
   * إعادة التوجيه الإجباري إلى HTTPS
4. **سجلات Route53**:

   * النطاق الرئيسي (`example.com`) A و AAAA للإشارة إلى CloudFront
   * خيار لإنشاء سجل `www.example.com`
5. **ملف `index.html` تجريبي** لاختبار الموقع مباشرة.

---

##  المخرجات

بعد التنفيذ، سيعرض Terraform:

* `bucket_name` – اسم حاوية S3
* `cloudfront_domain` – دومين CloudFront المؤقت (يُستخدم قبل اكتمال نشر DNS/SSL)
* `site_url` – رابط الموقع النهائي

---

##  ملاحظات

* **يجب أن تكون شهادة ACM الخاصة بـ CloudFront في منطقة `us-east-1`** (شرط من AWS).
* نشر وتحديث سجلات DNS قد يستغرق عدة دقائق.
* إذا عطّلت خيار `create_www_record` فسيتم إعداد النطاق الرئيسي فقط.

---

##  حذف الموارد

لحذف جميع الموارد التي أنشأها المشروع:

```bash
terraform destroy -auto-approve
```

---

##  الترخيص

مشروع مرخّص بـ MIT – يمكنك استخدامه أو تعديله بحرية.

```

 