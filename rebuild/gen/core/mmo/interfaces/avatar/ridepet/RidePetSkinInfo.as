// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.avatar.ridepet
{
   import mmo.interfaces.avatar.ActionInfo;
   
   public class RidePetSkinInfo
   {
      
      private var _actionMap:Object = {};
      
      public function RidePetSkinInfo()
      {
         super();
         this.initActionMap(this._actionMap);
      }
      
      public function getActionInfo(param1:String) : RidePetActionInfo
      {
         return this._actionMap[param1];
      }
      
      public function get haveStateRandomAction() : Boolean
      {
         return false;
      }
      
      public function getStandRandomAction(param1:Boolean) : String
      {
         return null;
      }
      
      protected function initActionMap(param1:Object) : void
      {
         param1[ActionInfo.ddzr] = RidePetActionInfo.create(ActionInfo.ddzr,"Action_ldzr");
         param1[ActionInfo.uuzr] = RidePetActionInfo.create(ActionInfo.uuzr,"Action_luzr");
         param1[ActionInfo.ldzr] = RidePetActionInfo.create(ActionInfo.ldzr,"Action_ldzr");
         param1[ActionInfo.rdzr] = RidePetActionInfo.create(ActionInfo.rdzr,"Action_ldzr",true);
         param1[ActionInfo.llzr] = RidePetActionInfo.create(ActionInfo.llzr,"Action_ldzr");
         param1[ActionInfo.rrzr] = RidePetActionInfo.create(ActionInfo.rrzr,"Action_ldzr",true);
         param1[ActionInfo.luzr] = RidePetActionInfo.create(ActionInfo.luzr,"Action_luzr");
         param1[ActionInfo.ruzr] = RidePetActionInfo.create(ActionInfo.ruzr,"Action_luzr",true);
         param1[ActionInfo.ddwr] = RidePetActionInfo.create(ActionInfo.ddwr,"Action_ldwr");
         param1[ActionInfo.uuwr] = RidePetActionInfo.create(ActionInfo.uuwr,"Action_luwr");
         param1[ActionInfo.ldwr] = RidePetActionInfo.create(ActionInfo.ldwr,"Action_ldwr");
         param1[ActionInfo.rdwr] = RidePetActionInfo.create(ActionInfo.rdwr,"Action_ldwr",true);
         param1[ActionInfo.llwr] = RidePetActionInfo.create(ActionInfo.llwr,"Action_ldwr");
         param1[ActionInfo.rrwr] = RidePetActionInfo.create(ActionInfo.rrwr,"Action_ldwr",true);
         param1[ActionInfo.luwr] = RidePetActionInfo.create(ActionInfo.luwr,"Action_luwr");
         param1[ActionInfo.ruwr] = RidePetActionInfo.create(ActionInfo.ruwr,"Action_luwr",true);
         param1[ActionInfo.ddsr] = RidePetActionInfo.create(ActionInfo.ddsr,"Action_ldsr");
         param1[ActionInfo.uusr] = RidePetActionInfo.create(ActionInfo.uusr,"Action_ldsr");
         param1[ActionInfo.ldsr] = RidePetActionInfo.create(ActionInfo.ldsr,"Action_ldsr");
         param1[ActionInfo.rdsr] = RidePetActionInfo.create(ActionInfo.rdsr,"Action_ldsr");
         param1[ActionInfo.lusr] = RidePetActionInfo.create(ActionInfo.lusr,"Action_ldsr");
         param1[ActionInfo.rusr] = RidePetActionInfo.create(ActionInfo.rusr,"Action_ldsr");
      }
   }
}

