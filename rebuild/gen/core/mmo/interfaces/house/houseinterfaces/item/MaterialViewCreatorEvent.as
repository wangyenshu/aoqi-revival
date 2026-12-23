// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house.houseinterfaces.item
{
   import flash.events.Event;
   
   public class MaterialViewCreatorEvent extends Event
   {
      
      public static const ON_GET_VIEW:String = "onCreateView";
      
      public static const ON_GET_SKETCH:String = "onCreateSketch";
      
      public var id:int;
      
      public var params:Object = {};
      
      public function MaterialViewCreatorEvent(param1:String, param2:int, param3:Object, param4:Boolean = false, param5:Boolean = false)
      {
         super(param1,param4,param5);
         this.id = param2;
         this.params = param3;
      }
   }
}

