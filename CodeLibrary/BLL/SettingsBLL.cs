using System.Collections.Generic;
using System.Data;
using GearGuruWeb.DAL;

namespace GearGuruWeb.BLL
{
    /// <summary>Business logic for application-wide settings (org info, SLA, notification prefs).</summary>
    public class SettingsBLL
    {
        private readonly SettingsDAL _dal = new SettingsDAL();

        public Dictionary<string, string> GetAll()
        {
            var table = _dal.GetAll();
            var dict = new Dictionary<string, string>();
            foreach (DataRow row in table.Rows)
                dict[row["SettingKey"].ToString()] = row["SettingValue"] == System.DBNull.Value ? "" : row["SettingValue"].ToString();
            return dict;
        }

        public string Get(string key, string defaultValue = "")
        {
            var all = GetAll();
            string value;
            return all.TryGetValue(key, out value) ? value : defaultValue;
        }

        public void Save(string key, string value)
        {
            _dal.Upsert(key, value);
        }
    }
}
