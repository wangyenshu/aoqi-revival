// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battlebackground
{
   import com.adobe.utils.StringUtil;
   import mmo.common.helper.ActUtil;
   import mmo.common.utils.dt.redisrank.render.NormalCellRenderer;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.play.globalfunctions.forSvc;
   
   internal class BackgroundPetIconCell extends NormalCellRenderer
   {
      
      public function BackgroundPetIconCell(param1:*)
      {
         super(param1);
      }
      
      public function get petId() : int
      {
         return _data as int;
      }
      
      override protected function initClickMap(param1:Object) : void
      {
         var map:Object = param1;
         super.initClickMap(map);
         map["btnGet"] = function():void
         {
            ActUtil.closeAll();
            ActUtil.goToGetPet(petId);
         };
      }
      
      override protected function setWhenDataNotEmpty() : void
      {
         super.setWhenDataNotEmpty();
         var _loc1_:IPetDictionaryDataService = forSvc(IPetDictionaryDataService);
         var _loc2_:PetDictionaryDataItem = _loc1_.getDataItemByRaceId(this.petId);
         var _loc3_:* = StringUtil.isNullOrEmpty(_loc2_.sendPlaceA);
         ActUtil.addPetIcon(this.petId,_setResPacker.getChild("spIcon"),PetIconType.FANG);
         _setResPacker.setVisible("btnGet",!_loc3_);
         _setResPacker.setVisible("spTag",_loc3_);
         _setResPacker.setVisible("itemNum",false);
         TipsManager.getInstance().removeTips(_setResPacker.getChild("spIcon"));
         TipsManager.getInstance().addTips(_setResPacker.getChild("spIcon"),_loc2_.orgName);
      }
   }
}

