output "web_public_ip" {
  description = "Public IP of the TravelMemory web server"
  value       = aws_instance.web.public_ip
}

output "web_private_ip" {
  description = "Private IP of the TravelMemory web server"
  value       = aws_instance.web.private_ip
}

output "database_private_ip" {
  description = "Private IP of the MongoDB server"
  value       = aws_instance.database.private_ip
}