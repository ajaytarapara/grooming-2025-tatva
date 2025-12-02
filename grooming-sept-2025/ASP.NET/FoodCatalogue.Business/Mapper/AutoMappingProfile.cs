

using AutoMapper;
using FoodCatalog.Model;
using FoodCatalog.Model.Request;

namespace FoodCatalogue.Business.Mapper
{
    public class AutoMappingProfile : Profile
    {
        public AutoMappingProfile()
        {
            CreateMap<Category, CategoryDto>().ReverseMap();
            CreateMap<Product, ProductDto>().ReverseMap();
        }
    }
}