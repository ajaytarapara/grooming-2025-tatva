
using System.Linq.Expressions;

namespace FoodCatalog.DataAccess.Interfaces
{
    public interface IRepository<T> where T : class
    {
        Task<IEnumerable<T>> GetAllAsync(Expression<Func<T, bool>>? filter = null, Func<IQueryable<T>, IOrderedQueryable<T>>? orderBy = null, params Expression<Func<T, object>>[] includes);
        Task<T?> GetFirstOrDefault(Expression<Func<T, bool>> filter, params Expression<Func<T, object>>[] includes);
        Task Add(T entity);
        Task Remove(T entity);
        Task Edit(T entity);
    }

}