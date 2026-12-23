// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanel.iconpanel
{
   import flash.events.Event;
   
   public class FormationPanelOperationEvent extends Event
   {
      
      public static const SELECT_LIGHT_UP_FINISH:String = "select_light_up_finish";
      
      public static const OPERATION_SUCCESS:String = "operation_success";
      
      public var params:Object;
      
      public function FormationPanelOperationEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
      
      public static function getSelectLightUpFinishEvent(param1:OperationCommandData) : FormationPanelOperationEvent
      {
         return new FormationPanelOperationEvent(SELECT_LIGHT_UP_FINISH,{"data":param1});
      }
   }
}

