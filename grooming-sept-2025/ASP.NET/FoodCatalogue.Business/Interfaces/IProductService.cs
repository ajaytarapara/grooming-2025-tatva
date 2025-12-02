using FoodCatalog.Model;
using FoodCatalog.Model.Request;

namespace FoodCatalogue.Business.Interfaces
{
    public interface IProductService
    {

        Task<IEnumerable<Product>> GetAllProductsAsync();
        Task<Product?> GetProductByIdAsync(int id);
        Task<Product> AddProductAsync(ProductDto productDto);
        Task<bool> UpdateProductAsync(int id, ProductDto productDto);
        Task<bool> DeleteProductAsync(int id);
    }
}