# Individual Capstone Reflection

Working on this Cybersecurity and Governance capstone helped me understand how security controls work together in a real Kubernetes environment.

One of the most important lessons was learning how to identify and reduce container vulnerabilities. Using Trivy, I compared the application image before and after remediation and reduced HIGH findings from 53 to 50. This showed me the importance of regularly scanning images and documenting vulnerabilities that cannot immediately be fixed.

I also gained practical experience with Kubernetes security. I tested service account permissions using kubectl auth can-i and applied NetworkPolicies to restrict database access. The connectivity tests helped demonstrate how default-deny policies can limit unauthorized traffic while preserving approved application communication.

Another important lesson was the value of repeatable security evidence. I used Trivy, Gitleaks, and Checkov in an automated script that collected timestamped reports in approximately six seconds. This made it easier to review security results and maintain evidence for governance and auditing.

The project also showed me that passing some security checks does not mean an environment is completely secure. Checkov identified seven configuration findings, and remaining HIGH image vulnerabilities required documentation and risk treatment.

Overall, this capstone improved my understanding of vulnerability management, Kubernetes security, access control, network segmentation, and security governance. It also gave me practical experience using tools that are relevant to cybersecurity and cloud infrastructure roles.
