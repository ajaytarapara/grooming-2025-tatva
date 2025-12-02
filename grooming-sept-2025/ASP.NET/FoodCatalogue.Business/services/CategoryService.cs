using AutoMapper;
using FoodCatalog.DataAccess.Interfaces;
using FoodCatalog.Model;
using FoodCatalog.Model.Request;
using FoodCatalog.Utility.Constant;
using FoodCatalogue.Business.Interfaces;
using static FoodCatalog.Utility.Exceptions;
using System.Linq.Dynamic.Core;

namespace FoodCatalogue.Business.Services
{
    public class CategoryService : ICategoryService
    {
        private readonly IUnitOfWork _unitOfWork;
        private readonly IMapper _mapper;
        private const string EntityName = "Category";

        public CategoryService(IUnitOfWork unitOfWork, IMapper mapper)
        {
            _unitOfWork = unitOfWork;
            _mapper = mapper;
        }

        // Return entity model list
        public async Task<IEnumerable<Category>> GetAllCategoriesAsync()
        {
            IEnumerable<Category> categories = await _unitOfWork.Category.GetAllAsync();
            return categories;
        }

        // Return single entity model by id
        public async Task<Category> GetCategoryByIdAsync(int id)
        {
            Category? category = await _unitOfWork.Category.GetFirstOrDefault(c => c.Id == id);
            if (category == null)
                throw new NotFoundException(ResponseMessages.NotFound(EntityName));

            return category;
        }

        // Use DTO for creation with validation
        public async Task<Category> AddCategoryAsync(CategoryDto categoryDto)
        {
            // Check if name already exists
            Category? existing = await _unitOfWork.Category.GetFirstOrDefault(
                c => c.Name.ToLower() == categoryDto.Name.Trim().ToLower()
            );
            if (existing != null)
                throw new ValidationException(ResponseMessages.AlreadyExists(EntityName));

            Category category = _mapper.Map<Category>(categoryDto);
            await _unitOfWork.Category.Add(category);
            await _unitOfWork.SaveAsync();

            return category; // returning entity with Id populated
        }

        // Use DTO for update with validation
        public async Task<bool> UpdateCategoryAsync(int id, CategoryDto categoryDto)
        {
            Category? existingCategory = await _unitOfWork.Category.GetFirstOrDefault(c => c.Id == id);
            if (existingCategory == null)
                throw new NotFoundException(ResponseMessages.NotFound(EntityName));

            // Check if another category with same name exists
            Category? duplicate = await _unitOfWork.Category.GetFirstOrDefault(
                c => c.Name.ToLower() == categoryDto.Name.Trim().ToLower() && c.Id != id
            );
            if (duplicate != null)
                throw new ValidationException(ResponseMessages.AlreadyExists(EntityName));

            _mapper.Map(categoryDto, existingCategory);
            await _unitOfWork.Category.Edit(existingCategory);
            await _unitOfWork.SaveAsync();

            return true;
        }

        public async Task<bool> DeleteCategoryAsync(int id)
        {
            Category? category = await _unitOfWork.Category.GetFirstOrDefault(c => c.Id == id);
            if (category == null)
                throw new NotFoundException(ResponseMessages.NotFound(EntityName));

            // Check if any products exist under this category
            bool hasProducts = (await _unitOfWork.Product.GetAllAsync(
                p => p.CategoryId == id
            )).Any();

            if (hasProducts)
                throw new ValidationException(
                    $"Cannot delete {EntityName} because products exist under this category."
                );

            await _unitOfWork.Category.Remove(category);
            await _unitOfWork.SaveAsync();

            return true;
        }

    }
}
