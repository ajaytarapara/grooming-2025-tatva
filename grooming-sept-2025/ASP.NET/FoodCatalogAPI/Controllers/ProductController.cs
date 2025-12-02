using FoodCatalog.Model;
using FoodCatalog.Model.Request;
using FoodCatalog.Utility.Constant;
using FoodCatalogue.Business.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace FoodCatalogAPI.Controllers
{
    [ApiController]
    [Authorize(Roles = "User")]
    [Route("api/[controller]")]
    public class ProductController : BaseController
    {
        private readonly IProductService _productService;
        private const string EntityName = "Product";

        public ProductController(IProductService productService)
        {
            _productService = productService;
        }

        [HttpGet]
        public async Task<IActionResult> GetProducts()
        {
            IEnumerable<Product> products = await _productService.GetAllProductsAsync();
            return SendResponse(products, ResponseMessages.RetrievedAll(EntityName));
        }

        [HttpGet("{id}")]
        public async Task<IActionResult> GetProduct(int id)
        {
            Product? product = await _productService.GetProductByIdAsync(id);
            if (product == null) return SendError(ResponseMessages.NotFound(EntityName), 404);
            return SendResponse(product, ResponseMessages.Retrieved(EntityName));
        }

        [HttpPost]
        public async Task<IActionResult> AddProduct([FromBody] ProductDto productDto)
        {
            if (!ModelState.IsValid)
                return SendError("Validation failed", 400);

            Product createdProduct = await _productService.AddProductAsync(productDto);
            return SendResponse(createdProduct, ResponseMessages.Created(EntityName), 201);
        }

        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateProduct(int id, [FromBody] ProductDto productDto)
        {
            if (!ModelState.IsValid)
                return SendError("Validation failed", 400);

            bool updated = await _productService.UpdateProductAsync(id, productDto);
            if (!updated) return SendError(ResponseMessages.NotFound(EntityName), 404);

            return SendResponse<object>(null, ResponseMessages.Updated(EntityName));
        }

        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteProduct(int id)
        {
            bool deleted = await _productService.DeleteProductAsync(id);
            if (!deleted) return SendError(ResponseMessages.NotFound(EntityName), 404);

            return SendResponse<object>(null, ResponseMessages.Deleted(EntityName));
        }
    }
}