// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.changeable
{
   import flash.events.EventDispatcher;
   
   public class ChangeableObject extends EventDispatcher implements IChangeableObject
   {
      
      protected var changeProperties:Array = [];
      
      protected var values:Object = {};
      
      public function ChangeableObject()
      {
         super();
      }
      
      public function setValue(param1:String, param2:Object) : void
      {
         var _loc3_:Object = null;
         if(this.values.hasOwnProperty(param1))
         {
            _loc3_ = this.values[param1];
         }
         if(param2 == _loc3_)
         {
            return;
         }
         this.values[param1] = param2;
         if(this.changeProperties.indexOf(param1) == -1)
         {
            this.changeProperties.push(param1);
         }
         this.dispatchPropertyChanged(param1,_loc3_,param2);
      }
      
      public function getValue(param1:String) : Object
      {
         if(this.values.hasOwnProperty(param1))
         {
            return this.values[param1];
         }
         return null;
      }
      
      protected function dispatchPropertyChanged(param1:String, param2:Object, param3:Object) : void
      {
         this.dispatchEvent(new PropertyChangeEvent(PropertyChangeEvent.onPropertyChanged,param1,param2,param3));
      }
      
      override public function toString() : String
      {
         var _loc2_:* = undefined;
         var _loc1_:String = "";
         for each(_loc2_ in this.changeProperties)
         {
            _loc1_ += _loc2_ + ":" + this.values[_loc2_] + " ";
         }
         return _loc1_;
      }
   }
}

