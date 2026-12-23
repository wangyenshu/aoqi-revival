// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.skin
{
   import flash.events.Event;
   
   public class SkinProxyEvent extends Event
   {
      
      public static const onRender:String = "onRender";
      
      public var top:Number = 0;
      
      public var action:String;
      
      public function SkinProxyEvent(param1:String, param2:Number, param3:String, param4:Boolean = false, param5:Boolean = false)
      {
         super(param1,param4,param5);
         this.top = param2;
         this.action = param3;
      }
   }
}

