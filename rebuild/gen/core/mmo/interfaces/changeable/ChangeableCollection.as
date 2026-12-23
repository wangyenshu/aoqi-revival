// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.changeable
{
   import flash.events.EventDispatcher;
   
   public class ChangeableCollection extends EventDispatcher implements IChangeableCollection
   {
      
      private var changeableObjects:Array = [];
      
      public function ChangeableCollection()
      {
         super();
      }
      
      public function getObjects() : Array
      {
         return this.changeableObjects;
      }
      
      public function addObject(param1:IChangeableObject) : void
      {
         if(this.changeableObjects.indexOf(param1) != -1)
         {
            return;
         }
         this.changeableObjects.push(param1);
         this.onAddObject(param1);
         param1.addEventListener(PropertyChangeEvent.onPropertyChanged,this.objectPropertyChanged);
         this.dispatchEvent(new ChangeableCollectionEvent(ChangeableCollectionEvent.onObjectPropertyChanged,param1,{}));
         this.dispatchEvent(new ChangeableCollectionEvent(ChangeableCollectionEvent.onAddObject,param1,{}));
      }
      
      protected function onAddObject(param1:IChangeableObject) : void
      {
      }
      
      public function removeObject(param1:IChangeableObject) : void
      {
         var _loc3_:ChangeableObject = null;
         var _loc2_:int = this.changeableObjects.indexOf(param1);
         if(_loc2_ != -1)
         {
            _loc3_ = this.changeableObjects[_loc2_];
            this.dispatchEvent(new ChangeableCollectionEvent(ChangeableCollectionEvent.onObjectPropertyChanged,_loc3_,{}));
            this.dispatchEvent(new ChangeableCollectionEvent(ChangeableCollectionEvent.onRemoveObject,_loc3_,{}));
         }
      }
      
      public function clear() : void
      {
         var _loc1_:IChangeableObject = null;
         for each(_loc1_ in this.changeableObjects)
         {
            _loc1_.removeEventListener(PropertyChangeEvent.onPropertyChanged,this.objectPropertyChanged);
         }
         this.changeableObjects = [];
      }
      
      private function objectPropertyChanged(param1:PropertyChangeEvent) : void
      {
         var _loc2_:Object = {
            "property":param1.property,
            "orgValue":param1.orgValue,
            "newValue":param1.newValue
         };
         this.dispatchEvent(new ChangeableCollectionEvent(ChangeableCollectionEvent.onObjectPropertyChanged,IChangeableObject(param1.target),_loc2_));
      }
   }
}

