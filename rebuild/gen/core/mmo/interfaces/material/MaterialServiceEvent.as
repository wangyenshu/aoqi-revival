// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material
{
   import flash.events.Event;
   
   public class MaterialServiceEvent extends Event
   {
      
      public static const onGetView:* = "onGetView";
      
      private var params:Object;
      
      public function MaterialServiceEvent(param1:String, param2:Object, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.params = param2;
      }
      
      public function get id() : int
      {
         return this.params.id;
      }
      
      public function get view() : MaterialViewContainer
      {
         return this.params.view;
      }
      
      public function get materialType() : int
      {
         return this.params.type;
      }
   }
}

