// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.campwar
{
   import flash.events.Event;
   
   public class CampWarEvent extends Event
   {
      
      public static const RSPN_VIEW_CAMP_INFO:String = "CampWar_RspnViewCampInfo";
      
      public static const RSPN_JOIN_CAMP:String = "CampWar_JoinCamp";
      
      public static const RSPN_SELF_INFO_UPDATE:String = "CampWar_RspnSelfInfoUpdate";
      
      public static const RSPN_SIGN_IN_FINISH:String = "CampWar_RspnSignInFinished";
      
      private var _params:Object;
      
      public function CampWarEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

