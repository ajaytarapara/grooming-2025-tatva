using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace FoodCatalog.Model.Request
{
    public class PagedQueryRequest
    {
        public string? Search { get; set; }        // Common search term
        public string? SortBy { get; set; }        // Property name to sort dynamically
        public bool SortDescending { get; set; } = false;
        public int Page { get; set; } = 1;         // Page number
        public int PageSize { get; set; } = 10;    // Number of items per page
    }
}