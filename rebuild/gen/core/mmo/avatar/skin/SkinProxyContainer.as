// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.skin
{
   import flash.display.Sprite;
   import flash.events.Event;
   import mmo.interfaces.IDispose;
   
   public class SkinProxyContainer extends Sprite implements IDispose
   {
      
      public static const onHide:String = "onHide";
      
      public static const onShow:String = "onShow";
      
      public var isSuspend:Boolean = false;
      
      private var removed:Boolean = false;
      
      public function SkinProxyContainer()
      {
         super();
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
         this.addEventListener(Event.ADDED_TO_STAGE,this.onAdded);
      }
      
      override public function set visible(param1:Boolean) : void
      {
         if(super.visible == param1)
         {
            return;
         }
         super.visible = param1;
         if(param1)
         {
            this.isSuspend = false;
            this.dispatchEvent(new Event(onShow));
         }
         else
         {
            this.isSuspend = true;
            this.dispatchEvent(new Event(onHide));
         }
      }
      
      private function onRemoved(param1:Event) : void
      {
         this.removed = true;
         this.isSuspend = true;
         this.dispatchEvent(new Event(onHide));
      }
      
      private function onAdded(param1:Event) : void
      {
         if(this.removed)
         {
            this.removed = false;
            this.isSuspend = false;
            this.dispatchEvent(new Event(onShow));
         }
      }
      
      public function dispose() : void
      {
         this.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
         this.removeEventListener(Event.ADDED_TO_STAGE,this.onAdded);
      }
   }
}

