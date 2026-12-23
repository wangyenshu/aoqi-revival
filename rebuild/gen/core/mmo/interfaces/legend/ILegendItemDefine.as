// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.legend
{
   import mmo.interfaces.legend.enumerations.LegendItemGroup;
   import mmo.interfaces.legend.enumerations.LegendItemType;
   
   public interface ILegendItemDefine
   {
      
      function get id() : int;
      
      function get name() : String;
      
      function get nameWithColor() : String;
      
      function get type() : LegendItemType;
      
      function get group() : LegendItemGroup;
      
      function get desc() : String;
      
      function get exchangable() : Boolean;
      
      function get levels() : int;
      
      function canBeInstalledByRaceId(param1:int) : Boolean;
      
      function levelDefine(param1:int) : ILegendItemLevelDefine;
   }
}

