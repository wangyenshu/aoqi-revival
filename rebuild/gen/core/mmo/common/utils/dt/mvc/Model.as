// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt.mvc
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.user.UserInfo;
   
   public class Model extends EventDispatcher
   {
      
      private var _eventClass:Class;
      
      public function Model(param1:Class)
      {
         super();
         this._eventClass = param1;
      }
      
      final override public function dispatchEvent(param1:Event) : Boolean
      {
         throw new Error("Can not dispatch event outer.");
      }
      
      protected function dispatchEventX(param1:String, param2:Object = null) : Boolean
      {
         return this.dispatchEventR(this._eventClass,param1,param2);
      }
      
      final protected function dispatchEventR(param1:Class, param2:String, param3:Object) : Boolean
      {
         return super.dispatchEvent(new param1(param2,param3));
      }
      
      protected function getLocalValueX(param1:Object) : Object
      {
         return LocalStore.getValue(param1,UserInfo.userName);
      }
      
      protected function setLocalValueX(param1:Object, param2:Object) : void
      {
         LocalStore.setValue(param1,param2,UserInfo.userName);
      }
   }
}

