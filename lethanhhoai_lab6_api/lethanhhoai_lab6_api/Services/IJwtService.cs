using lethanhhoai_lab6_api.Models;

namespace lethanhhoai_lab6_api.Services
{
    public interface IJwtService
    {
        string GenerateToken(User user);
    }
}
