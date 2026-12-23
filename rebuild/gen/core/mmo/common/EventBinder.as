// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import com.fairygui.GObject;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.IEventDispatcher;
   
   public class EventBinder
   {
      
      private var _items:Vector.<BinderItem>;
      
      public function EventBinder(param1:IEventDispatcher = null, param2:* = null)
      {
         super();
         this._items = new Vector.<BinderItem>();
         if(param1 != null)
         {
            this.attachDisplayObject(param1);
         }
      }
      
      public function bind(param1:IEventDispatcher, param2:String, param3:Function, param4:* = null) : EventBinder
      {
         this._items.push(new BinderItem(param1,param2,param3));
         return this;
      }
      
      public function unBind(param1:IEventDispatcher, param2:String, param3:Function, param4:* = null) : EventBinder
      {
         var _loc5_:int = 0;
         while(_loc5_ < this._items.length)
         {
            if(this._items[_loc5_].unBindIfMatch(param1,param2,param3))
            {
               this._items.splice(_loc5_,1);
               break;
            }
            _loc5_++;
         }
         return this;
      }
      
      public function unBindAll() : void
      {
         var _loc1_:BinderItem = null;
         for each(_loc1_ in this._items)
         {
            _loc1_.unBind();
         }
      }
      
      public function attachDisplayObject(param1:IEventDispatcher) : void
      {
         if(param1 is DisplayObject || param1 is GObject)
         {
            this.bind(param1,Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
            return;
         }
         throw new Error("The object you given should not dispatch event named \"REMOVED_FROM_STAGE\".");
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.unBindAll();
      }
   }
}

import flash.events.IEventDispatcher;

class BinderItem
{
   
   private var _target:IEventDispatcher;
   
   private var _type:String;
   
   private var _listener:Function;
   
   public function BinderItem(param1:IEventDispatcher, param2:String, param3:Function)
   {
      super();
      this._target = param1;
      this._type = param2;
      this._listener = param3;
      this._target.addEventListener(param2,param3);
   }
   
   public function unBind() : void
   {
      this._target.removeEventListener(this._type,this._listener);
   }
   
   public function unBindIfMatch(param1:IEventDispatcher, param2:String, param3:Function) : Boolean
   {
      if(this._target == param1 && this._type == param2 && this._listener == param3)
      {
         this.unBind();
         return true;
      }
      return false;
   }
}
