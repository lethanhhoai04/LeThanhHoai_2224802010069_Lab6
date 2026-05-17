using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;
using lethanhhoai_lab6_api.Data;
using lethanhhoai_lab6_api.DTOs;
using lethanhhoai_lab6_api.Models;

namespace lethanhhoai_lab6_api.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    [Authorize]
    public class UsersController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public UsersController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET api/users  — Admin, Staff
        [HttpGet]
        [Authorize(Roles = "Admin,Staff")]
        public async Task<IActionResult> GetAllUsers()
        {
            var users = await _context.Users
                .Select(u => new { u.Id, u.FullName, u.Email, u.Role })
                .ToListAsync();

            return Ok(users);
        }

        // GET api/users/{id}  — Admin, Staff
        [HttpGet("{id:int}")]
        [Authorize(Roles = "Admin,Staff")]
        public async Task<IActionResult> GetUserById(int id)
        {
            var user = await _context.Users.FindAsync(id);

            if (user == null)
                return NotFound(new { message = "User not found" });

            return Ok(new { user.Id, user.FullName, user.Email, user.Role });
        }

        // GET api/users/profile  — bất kỳ user đã login
        [HttpGet("profile")]
        public async Task<IActionResult> GetProfile()
        {
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);

            if (string.IsNullOrEmpty(userId))
                return Unauthorized();

            var user = await _context.Users.FindAsync(int.Parse(userId));

            if (user == null)
                return NotFound(new { message = "User not found" });

            return Ok(new { user.Id, user.FullName, user.Email, user.Role });
        }

        // PUT api/users/profile  — bất kỳ user đã login
        [HttpPut("profile")]
        public async Task<IActionResult> UpdateProfile([FromBody] UpdateProfileDTO dto)
        {
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (string.IsNullOrEmpty(userId)) return Unauthorized();

            var user = await _context.Users.FindAsync(int.Parse(userId));
            if (user == null) return NotFound(new { message = "User not found" });

            // Kiểm tra email mới có bị trùng với user khác không
            var emailExists = await _context.Users
                .AnyAsync(u => u.Email == dto.Email && u.Id != user.Id);
            if (emailExists)
                return BadRequest(new { message = "Email đã được sử dụng" });

            user.FullName = dto.FullName;
            user.Email    = dto.Email;
            await _context.SaveChangesAsync();

            return Ok(new { user.Id, user.FullName, user.Email, user.Role });
        }

        // DELETE api/users/{id}  — Admin
        [HttpDelete("{id:int}")]
        [Authorize(Roles = "Admin")]
        public async Task<IActionResult> DeleteUser(int id)
        {
            // Lấy id của admin đang đăng nhập
            var currentUserId = User.FindFirstValue(ClaimTypes.NameIdentifier);

            if (currentUserId == id.ToString())
                return BadRequest(new { message = "Không thể xóa chính mình" });

            var user = await _context.Users.FindAsync(id);

            if (user == null)
                return NotFound(new { message = "User not found" });

            if (user.Role == "Admin")
                return BadRequest(new { message = "Không thể xóa tài khoản Admin" });

            _context.Users.Remove(user);
            await _context.SaveChangesAsync();

            return Ok(new { message = "Delete user successfully" });
        }

        // PUT api/users/{id}/role  — Admin
        [HttpPut("{id:int}/role")]
        [Authorize(Roles = "Admin")]
        public async Task<IActionResult> ChangeRole(int id, [FromBody] ChangeRoleRequest dto)
        {
            var user = await _context.Users.FindAsync(id);

            if (user == null)
                return NotFound(new { message = "User not found" });

            user.Role = dto.Role;
            await _context.SaveChangesAsync();

            return Ok(new { message = "Change role successfully" });
        }
    }

    public class ChangeRoleRequest
    {
        public string Role { get; set; } = string.Empty;
    }
}
