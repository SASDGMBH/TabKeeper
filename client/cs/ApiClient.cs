using System.Net.Http;
using System.Net.Http.Json;
using System.Text.Json;
using System.Threading.Tasks;
using System.Collections.Generic;

namespace TabKeeper.Client
{
    public class ApiClient
    {
        private readonly HttpClient _http = new HttpClient();
        private string _baseUrl;
        private string? _token;

        public ApiClient(string baseUrl)
        {
            _baseUrl = baseUrl.EndsWith("/") ? baseUrl : baseUrl + "/";
        }

        private void EnsureAuth()
        {
            if (!string.IsNullOrEmpty(_token))
                _http.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", _token);
        }

        public async Task Register(string email, string password)
        {
            var res = await _http.PostAsJsonAsync(_baseUrl + "auth/register", new { email, password });
            res.EnsureSuccessStatusCode();
        }

        public async Task Login(string email, string password)
        {
            var res = await _http.PostAsJsonAsync(_baseUrl + "auth/login", new { email, password });
            res.EnsureSuccessStatusCode();
            var obj = await res.Content.ReadFromJsonAsync<JsonElement>();
            _token = obj.GetProperty("token").GetString();
            EnsureAuth();
        }

        public record Project(long id, string name);
        public record LinkItem(long id, string? title, string url, bool is_archived, string created_at);

        public async Task<List<Project>> GetProjects()
        {
            EnsureAuth();
            var list = await _http.GetFromJsonAsync<List<Project>>(_baseUrl + "projects");
            return list ?? new List<Project>();
        }

        public async Task<Project> AddProject(string name)
        {
            EnsureAuth();
            var res = await _http.PostAsJsonAsync(_baseUrl + "projects", new { name });
            res.EnsureSuccessStatusCode();
            return (await res.Content.ReadFromJsonAsync<Project>())!;
        }

        public async Task<List<LinkItem>> GetLinks(long projectId, bool archived = false)
        {
            EnsureAuth();
            var url = $"{_baseUrl}projects/{projectId}/links?archived={(archived ? 1 : 0)}";
            var list = await _http.GetFromJsonAsync<List<LinkItem>>(url);
            return list ?? new List<LinkItem>();
        }

        public async Task AddLink(long projectId, string url, string? title, string? note)
        {
            EnsureAuth();
            var res = await _http.PostAsJsonAsync(_baseUrl + "links", new { project_id = projectId, url, title, note });
            res.EnsureSuccessStatusCode();
        }

        public async Task ArchiveLink(long linkId)
        {
            EnsureAuth();
            var res = await _http.PostAsync(_baseUrl + $"links/{linkId}/archive", null);
            res.EnsureSuccessStatusCode();
        }
    }
}
