// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.avatar
{
   import flash.events.Event;
   
   public class AvatarProxyEvent extends Event
   {
      
      public static const onRender:String = "onRender";
      
      public static const onMoveTypeChanged:String = "onMoveTypeChanged";
      
      public var avatarProxy:IAvatarProxy;
      
      public function AvatarProxyEvent(param1:String, param2:IAvatarProxy, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.avatarProxy = param2;
      }
   }
}

