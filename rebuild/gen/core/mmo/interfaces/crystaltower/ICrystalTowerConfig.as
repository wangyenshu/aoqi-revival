// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.crystaltower
{
   public interface ICrystalTowerConfig
   {
      
      function get openDates() : Array;
      
      function get firstRoundStartTime() : Date;
      
      function get firstRoundEndTime() : Date;
      
      function get secondRoundStartTime() : Date;
      
      function get secondRoundEndTime() : Date;
      
      function get reviveCDInSecond() : int;
      
      function get lastTimeInMinute() : int;
      
      function getReviveCostMap(param1:int) : int;
   }
}

