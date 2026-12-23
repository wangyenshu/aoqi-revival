// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.legend
{
   public interface ILegendItemLevelDefine
   {
      
      function get name() : String;
      
      function get nameWithColor() : String;
      
      function get desc() : String;
      
      function get level() : int;
      
      function get define() : ILegendItemDefine;
      
      function get scoresNeed() : int;
      
      function get mark() : String;
      
      function get prop() : String;
      
      function getBattlePowerByRace(param1:int) : int;
   }
}

