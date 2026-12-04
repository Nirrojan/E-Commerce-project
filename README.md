# Nirrojan Cosmetics – AWS Cloud-Based E-Commerce Website

## 1. Project Overview

**Nirrojan Cosmetics** is a cloud-hosted cosmetics e-commerce website developed to provide customers with an online platform to explore beauty products, purchase cosmetics, and book beauty services.

The website uses a modern frontend and backend architecture, supported by AWS cloud services for application hosting, database management, caching, messaging, email notifications, and content delivery.

The project uses a custom domain purchased through **GoDaddy**:

**Website:** https://nirrojantest.shop

The application is designed around a three-tier architecture:

- **Presentation Layer:** React-based frontend for customer interaction.
- **Application Layer:** Flask backend for business logic and API processing.
- **Data Layer:** Amazon RDS MySQL for persistent application data.

AWS managed services are integrated to improve application availability, scalability, performance, and maintainability.

## 2. Website Features and Workflow

### 2.1 Main Website Features

The website provides the following functionality:

- **User Registration and Authentication:** Customers can register, log in, and access their accounts.
- **Product Catalogue:** Customers can browse cosmetics products and view product information.
- **Product Categories:** Products are organised into categories for easier navigation.
- **Shopping Cart:** Customers can add products to their cart and manage their selected items.
- **Product Checkout:** Customers can enter delivery details and proceed through the checkout interface.
- **Beauty Services:** Customers can explore available beauty services.
- **Therapist Management:** Customers can view available therapists associated with services.
- **Appointment Booking:** Customers can select services, therapists, and available appointment slots.
- **Appointment Management:** Customers can view and manage their bookings.
- **Appointment Cancellation:** Eligible appointments can be cancelled according to the application's cancellation policy.
- **Notifications:** Customers receive application notifications related to purchases, bookings, and cancellations.
- **Email Notifications:** Email notifications are processed through the background email service.
- **User Profile Management:** Customers can manage their account information and profile details.

### 2.2 Website Workflow

The general customer workflow is:

1. A customer visits `nirrojantest.shop`.
2. The website loads the frontend application.
3. The customer registers or logs in.
4. The customer browses products and categories.
5. Products can be added to the shopping cart and continued through checkout.
6. Customers can explore beauty services and available therapists.
7. Customers select an available appointment slot and submit a booking.
8. The backend validates the request and stores the relevant information in the database.
9. Background messaging and email services process applicable notifications.
10. Customers can view their orders, appointments, and notifications through their accounts.

## 3. Technologies Used

### 3.1 Frontend Technologies

| Technology | Purpose |
|---|---|
| React.js | Building reusable and interactive user interface components |
| Vite | Frontend development server and build tool |
| JavaScript | Frontend application logic |
| HTML5 | Website structure |
| CSS3 | Website styling |
| Bootstrap | Responsive layout and UI components |

### 3.2 Backend Technologies

| Technology | Purpose |
|---|---|
| Python | Backend programming language |
| Flask | Developing backend REST API endpoints |
| Flask-SQLAlchemy / SQLAlchemy | Database interaction and ORM |
| MySQL | Persistent application data storage |
| PyMySQL | MySQL database connectivity |
| JWT | User authentication and token-based access |
| Gunicorn | Running the Flask application in production |
| Pika | RabbitMQ messaging integration |
| Memcached client | Application caching integration |
| Boto3 / AWS SDK | AWS service integration where applicable |

## 4. AWS Cloud Infrastructure

The website is deployed using AWS cloud infrastructure. AWS managed services support the hosting, networking, database, caching, messaging, and delivery requirements of the application.

The infrastructure follows a three-tier cloud architecture with public and private subnets distributed across two Availability Zones.

### 4.1 Network Structure

The project uses a dedicated Virtual Private Cloud (VPC).

**VPC Details**

| Configuration | Details |
|---|---|
| VPC Name | Nirro-cosmo-vpc |
| IPv4 CIDR | 172.16.0.0/16 |
| Region | US East (N. Virginia) |
| Availability Zones | us-east-1a and us-east-1b |
| Public Subnets | One in each Availability Zone |
| Private Subnets | One in each Availability Zone |
| Internet Gateway | One |
| NAT Gateways | One in each public subnet |

#### Subnet Design

| Availability Zone | Subnet Type | CIDR |
|---|---|---|
| us-east-1a | Public Subnet | 172.16.1.0/24 |
| us-east-1a | Private Subnet | 172.16.11.0/24 |
| us-east-1b | Public Subnet | 172.16.2.0/24 |
| us-east-1b | Private Subnet | 172.16.22.0/24 |


The following diagram illustrates Nirro-cosmo-vpc diagram.

![vpc Diagram](docs/images/vpc-diagram.png)

The following diagram illustrates the proposed highly available AWS architecture for Nirrojan Cosmetics.

![Project Diagram](docs/images/diagram.png)


#### Network Traffic Flow

1. Users access the website using the custom domain `nirrojantest.shop`.
2. Amazon Route 53 resolves the domain and directs users to the CloudFront distribution.
3. Amazon CloudFront delivers static frontend content from the S3 bucket.
4. API requests matching `/api/*` are forwarded from CloudFront to the Application Load Balancer.
5. The Application Load Balancer distributes requests to the backend Elastic Beanstalk EC2 instances in private subnets.
6. Backend instances communicate with RDS, Memcached, and RabbitMQ through private network connections.
7. NAT Gateways allow private instances to initiate outbound internet connections when required.
8. The Internet Gateway provides internet connectivity to resources in the public subnets.
9. A Bastion Host in the public subnet of us-east-1a provides controlled administrative access to private resources.

## 5. AWS Services and Their Purposes

| AWS Service | Purpose in the Project |
|---|---|
| Amazon VPC | Provides an isolated virtual network for the application infrastructure. |
| Public and Private Subnets | Separate internet-facing resources from backend and database resources. |
| Internet Gateway | Enables internet connectivity for resources in public subnets. |
| NAT Gateway | Allows private EC2 instances to access external services without assigning public IP addresses. |
| Amazon Route 53 | Manages DNS records for the custom domain `nirrojantest.shop`. |
| AWS Certificate Manager (ACM) | Provides the SSL/TLS certificate used for HTTPS access through CloudFront. |
| Amazon CloudFront | Delivers frontend content globally and forwards API requests to the backend load balancer. |
| Amazon S3 | Stores the built frontend application files, including HTML, CSS, JavaScript, and images. |
| Elastic Beanstalk | Manages deployment and hosting of the Python Flask backend application. |
| Amazon EC2 | Runs the backend application instances managed by Elastic Beanstalk. |
| Application Load Balancer | Distributes incoming API traffic across backend EC2 instances. |
| Amazon RDS for MySQL | Stores application data such as users, products, orders, services, therapists, and appointments. |
| Amazon ElastiCache for Memcached | Caches frequently accessed information to reduce repeated database queries and improve response times. |
| Amazon MQ for RabbitMQ | Provides message queuing for asynchronous background processing. |
| Amazon SES | Sends application emails, including relevant booking and account notifications. |
| AWS IAM | Controls permissions for AWS resources and application access. |
| AWS Systems Manager (SSM) | Supports secure administrative access and management of EC2 instances. |

### 5.1 Why These Services Are Used

**Amazon S3 and CloudFront**

S3 stores the frontend build files. CloudFront distributes those files to website visitors and forwards backend API requests to the Application Load Balancer.

**Elastic Beanstalk and EC2**

Elastic Beanstalk simplifies backend deployment and environment management. EC2 instances execute the Flask application.

**Application Load Balancer**

The ALB distributes incoming requests between backend instances. This supports horizontal scaling and helps prevent traffic from depending on a single application instance.

**Amazon RDS**

RDS provides a managed MySQL database for storing the website's persistent information.

**Amazon ElastiCache – Memcached**

Memcached stores frequently requested data in memory. This reduces repeated database access and can improve application performance.

**Amazon MQ – RabbitMQ**

RabbitMQ provides asynchronous communication between application components. It allows background tasks, such as email processing, to be handled independently of the main web request.

**Amazon SES**

SES provides an AWS-managed email delivery service for application notifications.

**Amazon Route 53 and ACM**

Route 53 manages the website's DNS records, while ACM provides the certificate required for HTTPS communication through CloudFront.

## 6. Security Groups

Security groups act as virtual firewalls that control inbound and outbound traffic to AWS resources.

The project uses separate security groups to control communication between infrastructure components.

| Security Group | Attached Resource | Purpose |
|---|---|---|
| alb-sg | Application Load Balancer | Allows permitted HTTP/HTTPS traffic from website users and CloudFront. |
| backend-sg | Elastic Beanstalk EC2 Instances | Allows backend application traffic from the ALB and required connections to private services. |
| memcache-sg | ElastiCache Memcached | Allows Memcached traffic from authorised backend instances. |
| rabbitmq-sg | Amazon MQ RabbitMQ | Allows messaging and management connections from authorised resources. |
| rds-sg | Amazon RDS MySQL | Allows MySQL database connections from authorised backend and administrative resources. |

### 6.1 Security Group Communication

The intended communication flow is:

- Internet users → CloudFront → ALB
- ALB → Backend EC2 instances
- Backend EC2 instances → RDS MySQL
- Backend EC2 instances → Memcached
- Backend EC2 instances → RabbitMQ
- Backend EC2 instances → SES through the required AWS connectivity and permissions
- Bastion Host → Private resources for authorised administration

Database, cache, and messaging services should not be directly exposed to the public internet. Their inbound rules should permit only the required traffic from trusted security groups or administrative sources.

The following image shows security group.

![Subnet group](docs/images/sg.png)

## 7. Detailed Project Implementation and Testing

The detailed implementation process, AWS configuration screenshots, deployment procedures, and testing evidence are maintained separately in the repository's `docs` folder.

The documentation includes the configuration and implementation of the AWS services, backend integration, network setup, and application testing.

### 7.1 Implementation Documentation

The `docs` folder contains supporting documentation covering:

- VPC and subnet configuration
- Internet Gateway and NAT Gateway configuration
- Route tables and network connectivity
- Security group configuration
- Route 53 domain configuration
- ACM certificate configuration
- S3 frontend hosting
- CloudFront distribution configuration
- Elastic Beanstalk backend deployment
- Application Load Balancer configuration
- RDS MySQL database setup
- ElastiCache Memcached integration
- Amazon MQ RabbitMQ configuration
- Amazon SES email integration
- Bastion Host and administrative access

### 7.2 Testing and Results

Testing reports and supporting evidence are also maintained in the `docs` folder.

These include:

- Website frontend and backend connectivity tests
- Backend API health checks
- Database connectivity and query tests
- Memcached cache testing and performance metrics
- RabbitMQ connection and message-processing tests
- Email delivery tests
- Application Load Balancer target health checks
- CloudFront content delivery and API routing tests

Screenshots, command-line outputs, AWS console results, and monitoring graphs are provided as supporting evidence where available.

For the complete implementation procedures and testing results, refer to the **`docs/`** directory.

## 8. Proposed High Availability and Scalability

The proposed architecture is designed to support availability across two AWS Availability Zones.

The intended improvements include:

- Deploying backend EC2 instances across both Availability Zones.
- Using an Application Load Balancer to distribute incoming application traffic.
- Using NAT Gateways in both public subnets.
- Using Multi-AZ RDS for database availability.
- Distributing cache nodes across Availability Zones.
- Deploying RabbitMQ with a multi-AZ cluster configuration.
- Using managed AWS services to reduce infrastructure management overhead.

These are architecture goals. Refer to the implementation and test documentation for the actual deployment configuration of each service.

## 9. Repository Structure

```text
E-Commerce-project/
│
├── README.md
├── .gitignore
│
├── frontend/
│   ├── src/
│   │   ├── components/
│   │   ├── context/
│   │   ├── data/
│   │   ├── lib/
│   │   └── pages/
│   ├── index.html
│   ├── package.json
│   ├── package-lock.json
│   ├── vite.config.js
│   └── README.md
│
├── backend/
│   ├── routes/
│   ├── services/
│   ├── workers/
│   ├── .ebextensions/
│   ├── app.py
│   ├── cache_service.py
│   ├── config.py
│   ├── extensions.py
│   ├── init_db.py
│   ├── models.py
│   ├── rabbitmq_service.py
│   ├── wsgi.py
│   ├── Procfile
│   └── requirements.txt
│
├── db/
│   └── ecommerce_db_complete.sql
│
└── docs/
    │
    ├── images/
    │   ├── diagram.png
    │   ├── vpc-diagram.png
    │   ├── sg.png
    │
    ├── Implementation.pdf
    │
    └── Project-Demo-and-Testing-Report.pdf
```


## 10. Conclusion

Nirrojan Cosmetics demonstrates the development and deployment of a full-stack e-commerce application using modern web technologies and AWS cloud services.

The project combines React, Flask, and MySQL with AWS infrastructure services for application hosting, content delivery, networking, caching, messaging, and email notifications.

It provides practical experience in cloud architecture, backend deployment, managed database integration, application monitoring, security configuration, and cloud-based application testing.