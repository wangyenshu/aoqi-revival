// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house.houseinterfaces
{
   import flash.events.Event;
   
   public class HouseEvent extends Event
   {
      
      public static const ON_EDIT:String = "onEdit";
      
      public static const ON_EXIT_EDIT:String = "onExitEdit";
      
      public static const ON_SAVE:String = "onSave";
      
      public static const ON_OPEN_STORAGE:String = "onOpenStorage";
      
      public static const ON_DRAG_MATERIAL:String = "onDragMaterial";
      
      public static const ON_CHOOSE_MATERIAL:String = "onChooseMaterial";
      
      public static const onLeaveRoom:String = "onLeaveRoom";
      
      private var _params:Object;
      
      public function HouseEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
      
      override public function clone() : Event
      {
         return new HouseEvent(type,this._params);
      }
   }
}

