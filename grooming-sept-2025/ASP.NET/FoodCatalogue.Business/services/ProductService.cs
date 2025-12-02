using AutoMapper;
using FoodCatalog.DataAccess.Interfaces;
using FoodCatalog.Model;
using FoodCatalog.Model.Request;
using FoodCatalog.Utility.Constant;
using FoodCatalogue.Business.Interfaces;
using static FoodCatalog.Utility.Exceptions;

namespace FoodCatalogue.Business.Services
{
    public class ProductService : IProductService
    {
        private readonly IUnitOfWork _unitOfWork;
        private readonly IMapper _mapper;
        private const string EntityName = "Product";

        public ProductService(IUnitOfWork unitOfWork, IMapper mapper)
        {
            _unitOfWork = unitOfWork;
            _mapper = mapper;
        }

        public async Task<IEnumerable<Product>> GetAllProductsAsync()
        {
            IEnumerable<Product> products = await _unitOfWork.Product.GetAllAsync(
                null,
                null,
                p => p.Category
            );
            return products;
        }

        public async Task<Product> GetProductByIdAsync(int id)
        {
            Product? product = await _unitOfWork.Product.GetFirstOrDefault(
                p => p.Id == id,
                p => p.Category
            );

            if (product == null)
                throw new NotFoundException(ResponseMessages.NotFound(EntityName));

            return product;
        }

        public async Task<Product> AddProductAsync(ProductDto productDto)
        {
            // Check if category exists
            Category? category = await _unitOfWork.Category.GetFirstOrDefault(c => c.Id == productDto.CategoryId);
            if (category == null)
                throw new ValidationException("Category does not exist for this product.");

            // Optional: Check for duplicate product name under the same category
            Product? duplicate = await _unitOfWork.Product.GetFirstOrDefault(
                p => p.Name.ToLower() == productDto.Name.Trim().ToLower()
                     && p.CategoryId == productDto.CategoryId
            );
            if (duplicate != null)
                throw new ValidationException($"Product '{productDto.Name}' already exists in this category.");

            Product product = _mapper.Map<Product>(productDto);
            await _unitOfWork.Product.Add(product);
            await _unitOfWork.SaveAsync();

            return product;
        }

        public async Task<bool> UpdateProductAsync(int id, ProductDto productDto)
        {
            Product? existingProduct = await _unitOfWork.Product.GetFirstOrDefault(p => p.Id == id);
            if (existingProduct == null)
                throw new NotFoundException(ResponseMessages.NotFound(EntityName));

            // Check if category exists
            Category? category = await _unitOfWork.Category.GetFirstOrDefault(c => c.Id == productDto.CategoryId);
            if (category == null)
                throw new ValidationException("Category does not exist for this product.");

            // Optional: Check for duplicate product name under same category (ignore current product)
            Product? duplicate = await _unitOfWork.Product.GetFirstOrDefault(
                p => p.Name.ToLower() == productDto.Name.Trim().ToLower()
                     && p.CategoryId == productDto.CategoryId
                     && p.Id != id
            );
            if (duplicate != null)
                throw new ValidationException($"Product '{productDto.Name}' already exists in this category.");

            _mapper.Map(productDto, existingProduct);
            await _unitOfWork.Product.Edit(existingProduct);
            await _unitOfWork.SaveAsync();

            return true;
        }

        public async Task<bool> DeleteProductAsync(int id)
        {
            Product? product = await _unitOfWork.Product.GetFirstOrDefault(p => p.Id == id);
            if (product == null)
                throw new NotFoundException(ResponseMessages.NotFound(EntityName));

            await _unitOfWork.Product.Remove(product);
            await _unitOfWork.SaveAsync();

            return true;
        }
    }
}
