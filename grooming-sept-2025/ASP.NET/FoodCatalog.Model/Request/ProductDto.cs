using System.ComponentModel.DataAnnotations;

namespace FoodCatalog.Model.Request
{
    public class ProductDto
    {
        [Required(ErrorMessage = "Product name is required")]
        [MaxLength(100, ErrorMessage = "Product name cannot exceed 100 characters")]
        public string Name { get; set; } = string.Empty;

        [Required(ErrorMessage = "Dish name is required")]
        [MaxLength(150, ErrorMessage = "Dish name cannot exceed 150 characters")]
        public string DishName { get; set; } = string.Empty;

        [Required(ErrorMessage = "Category is required")]
        public int CategoryId { get; set; }
    }
}