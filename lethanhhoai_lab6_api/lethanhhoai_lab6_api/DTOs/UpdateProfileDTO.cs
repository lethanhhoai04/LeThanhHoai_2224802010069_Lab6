using System.ComponentModel.DataAnnotations;

namespace lethanhhoai_lab6_api.DTOs
{
    public class UpdateProfileDTO
    {
        [Required]
        public string FullName { get; set; } = string.Empty;

        [Required]
        [EmailAddress]
        public string Email { get; set; } = string.Empty;
    }
}
