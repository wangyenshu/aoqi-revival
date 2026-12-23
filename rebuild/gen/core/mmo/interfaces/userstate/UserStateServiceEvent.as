// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.userstate
{
   import flash.events.Event;
   
   public class UserStateServiceEvent extends Event
   {
      
      public static const onUserStateChanged:String = "onUserStateChanged";
      
      public var userName:String;
      
      public var userState:UserStateInfo;
      
      public function UserStateServiceEvent(param1:String, param2:String, param3:UserStateInfo, param4:Boolean = false, param5:Boolean = false)
      {
         super(param1,param4,param5);
         this.userName = param2;
         this.userState = param3;
      }
   }
}

