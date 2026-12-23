// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.homeland
{
   import flash.events.Event;
   
   public class HomelandServiceEvent extends Event
   {
      
      public static const APPLY_JOIN_HOMELAND:String = "APPLY_JOIN_HOMELAND";
      
      public static const BE_INVITED_JOIN_HOMELAND:String = "BE_INVITED_JOIN_HOMELAND";
      
      public static const BE_KICKED:String = "BE_KICKED";
      
      public static const HOMELAND_DISBAND:String = "HOMELAND_DISBAND";
      
      public static const HOMELAND_LEVEL_UP:String = "HOMELAND_LEVEL_UP";
      
      public static const HOMELAND_MEMBER_CHANGE:String = "HOMELAND_MEMBER_CHANGE";
      
      public static const HOMELAND_PERSIONAL_MOP_CHANGE:String = "HOMELAND_PERSIONAL_MOP_CHANGE";
      
      public static const HOMELAND_MEMBERTYPE_CHANGE:String = "HOMELAND_MEMBERTYPE_CHANGE";
      
      public static const HOMELAND_COMMONINFO_CHANGE:String = "HOMELAND_COMMONINFO_CHANGE";
      
      public static const HOMELAND_BUY_FACILITY_SUCC:String = "HOMELAND_BUY_FACILITY_SUCC";
      
      public static const JOIN_HOMELAND:String = "JOIN_HOMELAND";
      
      public static const onGetNewHomeLandTalk:String = "onGetNewHomeLandTalk";
      
      private var _params:Object;
      
      public function HomelandServiceEvent(param1:String, param2:Object = null)
      {
         this._params = param2;
         super(param1,bubbles,cancelable);
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

