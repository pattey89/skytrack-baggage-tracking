
# Email notification variable

variable "notification_email" {
  description = "Email address for SkyTrack notifications"
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.notification_email))
    error_message = "A valid email address must be provided."
  }
}

# SMS feature flag

variable "enable_sms_notifications" {
  description = "Enable SMS notifications for operational alerts"
  type        = bool
  default     = false
}

# Optional SMS notification variable

variable "notification_phone" {
  description = "Phone number in international E.164 format"
  type        = string
  sensitive   = true
  default     = null

  validation {
    condition = (
      var.notification_phone == null
      ? !var.enable_sms_notifications
      : can(regex("^\\+[1-9][0-9]{1,14}$", var.notification_phone))
    )

    error_message = "Provide a valid E.164 phone number when SMS is enabled."
  }
}
