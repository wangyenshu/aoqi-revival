// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.user
{
   import flash.events.Event;
   
   public class UserNameEvent extends Event
   {
      
      public static const getNameById:String = "getNameById";
      
      public static const getNicknameByName:String = "getNicknameByName";
      
      public static const onChangeNickname:String = "onChangeNickname";
      
      public static const getNameByNickname:String = "getNameByNickname";
      
      private var _nameMap:Object;
      
      public function UserNameEvent(param1:String, param2:Object)
      {
         super(param1);
         this._nameMap = param2;
      }
      
      public function get nameMap() : Object
      {
         return this._nameMap;
      }
   }
}

