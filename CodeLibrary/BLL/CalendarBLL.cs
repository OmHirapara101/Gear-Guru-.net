using System;
using System.Collections.Generic;
using System.Data;
using GearGuruWeb.DAL;
using GearGuruWeb.Models;

namespace GearGuruWeb.BLL
{
    /// <summary>Business logic for the scheduling / calendar module.</summary>
    public class CalendarBLL
    {
        private readonly CalendarDAL _dal = new CalendarDAL();

        public List<CalendarEvent> GetByMonth(int year, int month)
        {
            var table = _dal.GetByMonth(year, month);
            var list = new List<CalendarEvent>();
            foreach (DataRow row in table.Rows)
            {
                list.Add(new CalendarEvent
                {
                    EventId = Convert.ToInt32(row["EventId"]),
                    EventCode = row["EventCode"].ToString(),
                    Title = row["Title"].ToString(),
                    EventDate = Convert.ToDateTime(row["EventDate"]),
                    RequestId = row["RequestId"] == DBNull.Value ? (int?)null : Convert.ToInt32(row["RequestId"]),
                    AssignedToUserId = row["AssignedToUserId"] == DBNull.Value ? (int?)null : Convert.ToInt32(row["AssignedToUserId"]),
                    AssignedToName = row["AssignedToName"] == DBNull.Value ? null : row["AssignedToName"].ToString(),
                    Priority = row["Priority"].ToString(),
                    EventType = row["EventType"].ToString()
                });
            }
            return list;
        }

        public void ScheduleEvent(CalendarEvent ev)
        {
            if (string.IsNullOrWhiteSpace(ev.Title))
                throw new ArgumentException("Event title is required.");
            _dal.Insert(ev);
        }
    }
}
