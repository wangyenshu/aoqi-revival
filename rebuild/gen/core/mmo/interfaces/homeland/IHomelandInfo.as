// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.homeland
{
   public interface IHomelandInfo
   {
      
      function get homelandId() : int;
      
      function get homelandName() : String;
      
      function get level() : int;
      
      function get patriarch() : String;
      
      function get memberType() : int;
      
      function get memberNum() : int;
      
      function get inviteHomelandIds() : Array;
      
      function get joinHomelandTime() : Number;
      
      function get lastLoginTime() : Number;
      
      function get gardenId() : int;
      
      function get totalHomelandMoney() : int;
      
      function get personalProperity() : int;
      
      function get personalHomelandMoney() : int;
      
      function get weeklyHomelandMoney() : int;
      
      function get popularity() : int;
      
      function get facility() : int;
      
      function get homelandProsperity() : int;
      
      function get maxHistoryHomelandProsperity() : int;
      
      function get newcomerHistoryCommonHomelandMoney() : int;
      
      function get canJoinNewcomerHomeland() : Boolean;
      
      function get isInNewcomerHomeland() : Boolean;
   }
}

