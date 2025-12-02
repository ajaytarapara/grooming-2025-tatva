using FoodCatalog.Model;
using FoodCatalog.Model.Request;
using FoodCatalog.Utility.Constant;
using FoodCatalogue.Business.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace FoodCatalogAPI.Controllers
{
    [ApiController]
    [Authorize(Roles = "Admin")]
    [Route("api/[controller]")]
    public class CategoryController : BaseController
    {
        private readonly ICategoryService _categoryService;
        private const string EntityName = "Category";

        public CategoryController(ICategoryService categoryService)
        {
            _categoryService = categoryService;
        }

        // GET: api/Category
        [HttpGet]
        public async Task<IActionResult> GetCategories()
        {
            IEnumerable<Category> categories = await _categoryService.GetAllCategoriesAsync();
            return SendResponse(categories, ResponseMessages.RetrievedAll(EntityName));
        }

        // GET: api/Category/5
        [HttpGet("{id}")]
        public async Task<IActionResult> GetCategory(int id)
        {
            Category category = await _categoryService.GetCategoryByIdAsync(id);
            return SendResponse(category, ResponseMessages.Retrieved(EntityName));
        }

        // POST: api/Category
        [HttpPost]
        public async Task<IActionResult> AddCategory([FromBody] CategoryDto categoryDto)
        {
            Category createdCategory = await _categoryService.AddCategoryAsync(categoryDto);
            return SendResponse(createdCategory, ResponseMessages.Created(EntityName), 201);
        }

        // PUT: api/Category/5
        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateCategory(int id, [FromBody] CategoryDto categoryDto)
        {
            bool updated = await _categoryService.UpdateCategoryAsync(id, categoryDto);
            if (!updated) return SendError(ResponseMessages.NotFound(EntityName), 404);
            return SendResponse<object>(null, ResponseMessages.Updated(EntityName));
        }

        // DELETE: api/Category/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteCategory(int id)
        {
            bool deleted = await _categoryService.DeleteCategoryAsync(id);
            if (!deleted) return SendError(ResponseMessages.NotFound(EntityName), 404);
            return SendResponse<object>(null, ResponseMessages.Deleted(EntityName));
        }
    }
}
