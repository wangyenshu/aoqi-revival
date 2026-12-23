// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.emulator
{
   import com.fairygui.GObject;
   import com.fairygui.event.StateChangeEvent;
   import flash.events.Event;
   import mmo.common.CommonUtil;
   
   public class TabEmulator extends ViewStackEmulator
   {
      
      public var selectHandler:Function;
      
      public function TabEmulator(param1:GObject = null)
      {
         super(param1);
      }
      
      override public function set source(param1:*) : void
      {
         this.source && this.onRemoved();
         super.source = param1;
         if(Boolean(param1))
         {
            this.source.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
            this._controller.addEventListener(StateChangeEvent.CHANGED,this.onStateChanged);
         }
      }
      
      override public function set selectedIndex(param1:int) : void
      {
         if(this._controller.selectedIndex == param1)
         {
            CommonUtil.applyCallback(this.selectHandler,[param1]);
         }
         else
         {
            this._controller.selectedIndex = param1;
         }
      }
      
      private function onRemoved(param1:Event = null) : void
      {
         this.source.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
         this._controller.removeEventListener(StateChangeEvent.CHANGED,this.onStateChanged);
      }
      
      private function onStateChanged(param1:StateChangeEvent) : void
      {
         CommonUtil.applyCallback(this.selectHandler,[this._controller.selectedIndex]);
      }
   }
}

