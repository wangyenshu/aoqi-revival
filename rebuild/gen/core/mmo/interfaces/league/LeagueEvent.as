// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.league
{
   import flash.events.Event;
   
   public class LeagueEvent extends Event
   {
      
      public static const LEAGUE_INFO_CHANGE:String = "league_info_change";
      
      public static const BE_INVITE:String = "be_invite";
      
      public static const CREATE_LEAGUE:String = "create_league";
      
      public static const JOIN_LEAGUE:String = "join_league";
      
      public static const QUIT_LEAGUE:String = "quit_league";
      
      public static const CONTRIBUTION_COIN_CHANGE:String = "contribution_coin_change";
      
      public static const CONTRIBUTION_VALUE_CHANGE:String = "contribution_value_change";
      
      public static const MY_JOB_CHANGE:String = "my_job_change";
      
      public static const MY_LV_CHANGE:String = "my_lv_change";
      
      public static const ENTER_LEAGUE_SCENE:String = "enter_league_scene";
      
      public static const QUIT_LEAGUE_SCENE:String = "quit_league_scene";
      
      public static const BUILDING_LV_CHANGE:String = "building_lv_change";
      
      public static const BUILDING_SKIN_CHANGE:String = "building_skin_change";
      
      public static const RECV_CHAT:String = "recv_chat";
      
      private var _params:Object;
      
      public function LeagueEvent(param1:String, param2:Object = null)
      {
         super(param1,bubbles,cancelable);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

