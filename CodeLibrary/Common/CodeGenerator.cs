namespace GearGuruWeb.Common
{
    /// <summary>Small formatting helpers for human-readable, sequential business codes.</summary>
    public static class CodeGenerator
    {
        public static string FormatEmployeeCode(int sequence)
        {
            return "T" + sequence.ToString("D3");
        }
    }
}
