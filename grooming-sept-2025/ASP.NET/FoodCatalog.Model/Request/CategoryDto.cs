using System.ComponentModel.DataAnnotations;

namespace FoodCatalog.Model.Request
{
    public class CategoryDto
    {
        [Required(ErrorMessage = "Category name is required")]
        [MaxLength(100, ErrorMessage = "Category name cannot exceed 100 characters")]
        public string Name { get; set; } = string.Empty;
    }

}