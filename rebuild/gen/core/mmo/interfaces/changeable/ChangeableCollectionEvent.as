// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.changeable
{
   import flash.events.Event;
   
   public class ChangeableCollectionEvent extends Event
   {
      
      public static const onAddObject:String = "onAddObject";
      
      public static const onRemoveObject:String = "onRemoveObject";
      
      public static const onObjectPropertyChanged:String = "onObjectPropertyChanged";
      
      private var _object:IChangeableObject;
      
      private var _params:Object;
      
      public function ChangeableCollectionEvent(param1:String, param2:IChangeableObject, param3:Object, param4:Boolean = false, param5:Boolean = false)
      {
         super(param1,param4,param5);
         this._object = param2;
         this._params = param3;
      }
      
      public function get object() : IChangeableObject
      {
         return this._object;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

