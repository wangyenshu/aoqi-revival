// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.family
{
   import flash.events.Event;
   
   public class FamilyEvent extends Event
   {
      
      public static const APPLY_PASS:String = "APPLY_PASS";
      
      public static const BE_INVITED_JOIN_FAMILY:String = "BE_INVITED_JOIN_FAMILY";
      
      public static const BE_KICKED:String = "BE_KICKED";
      
      public static const APPLY_JOIN_FAMILY:String = "APPLY_JOIN_FAMILY";
      
      public static const FAMILY_DISBAND:String = "FAMILY_DISBAND";
      
      public static const UPDATE_FAMILY_INFO:String = "UPDATE_FAMILY_INFO";
      
      public static const CLEAR_FAMILY_INFO:String = "CLEAR_FAMILY_INFO";
      
      public static const CLOSE_CREATE_PANEL:String = "CLOSE_CREATE_PANEL";
      
      public static const CLOSE_HUD_PANEL:String = "CLOSE_HUD_PANEL";
      
      public static const UPDATE_CONTRIBUTION:String = "UPDATE_CONTRIBUTION";
      
      public static const MEMBER_TYPE_CHANGED:String = "MEMBER_TYPE_CHANGED";
      
      public static const FAMILY_LEVEL_CHANGED:String = "FAMILY_LEVEL_CHANGED";
      
      public static const SEND_PASSWORD_PROTECTION_ANSWER:String = "SEND_PASSWORD_PROTECTION_ANSWER";
      
      public static const ANSWER_PASSWORD_PROTECTION_RIGHT:String = "ANSWER_PASSWORD_PROTECTION_RIGHT";
      
      public static const ANSWER_PASSWORD_PROTECTION_WRONG:String = "ANSWER_PASSWORD_PROTECTION_WRONG";
      
      public static const UPDATE_FAMILY_FUND:String = "UPDATE_FAMILY_FUND";
      
      public static const INVITE_TOBE_STAR:String = "INVITE_TOBE_STAR";
      
      public static const STAR_QUIT_FAMILY:String = "STAR_QUIT_FAMILY";
      
      private var _params:Object;
      
      public function FamilyEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
      
      override public function clone() : Event
      {
         return new FamilyEvent(this.type,this.params);
      }
   }
}

