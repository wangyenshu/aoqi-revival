// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.componet
{
   import com.adobe.utils.StringUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import mmo.common.dialog.NewDialog;
   import mmo.common.helper.ActUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.interfaces.petcollection.IPetCollection;
   import mmo.map.config.HotIconItem;
   import mmo.map.config.HotIconUnitInfo;
   import mmo.map.panel.MapServiceUtil;
   import mmo.map.tips.TipsResourceReader;
   import mmo.play.dialog.InteractUtil;
   
   public class HotIconGroupSp extends Sprite
   {
      
      private static const HOT_ICON_CONTAINER_CLS:String = "mmo.map.HotIconContainer_Res";
      
      private static const HOT_ICON_DEFAULT_CLS:String = "mmo.map.HotIcon_Default";
      
      private var _hotIconcontainer:String;
      
      private var _arrayItems:Array;
      
      public function HotIconGroupSp(param1:String = "area")
      {
         super();
         this._hotIconcontainer = param1;
         this.initIcons();
      }
      
      public function onAdd2Stage() : void
      {
         var _loc1_:HotIconItem = null;
         var _loc2_:MovieClip = null;
         var _loc3_:HotIconUnitInfo = null;
         var _loc4_:int = 0;
         while(_loc4_ < this._arrayItems.length)
         {
            _loc1_ = this._arrayItems[_loc4_];
            _loc2_ = _loc1_.mcIcon;
            _loc3_ = _loc1_.info;
            if(_loc3_ != null)
            {
               TipsManager.getInstance().addTips(_loc2_,_loc3_.tipContent);
            }
            else if(ActUtil.isDebug())
            {
               NewDialog.showSucceedMessage("【测试环境显示】请检查(tipsresource.xml)配置中的【hoticons】节点的配置是否正确！icon.name：" + _loc2_.name);
            }
            _loc4_++;
         }
      }
      
      public function onRemoveFromStage() : void
      {
      }
      
      public function setShowHotIcon(param1:int) : void
      {
         var _loc2_:HotIconItem = null;
         var _loc3_:MovieClip = null;
         var _loc4_:HotIconUnitInfo = null;
         var _loc5_:int = 0;
         while(_loc5_ < this._arrayItems.length)
         {
            _loc2_ = this._arrayItems[_loc5_];
            _loc3_ = _loc2_.mcIcon;
            _loc4_ = _loc2_.info;
            _loc3_.visible = _loc4_.mapFrame == param1;
            _loc5_++;
         }
      }
      
      private function initIcons() : void
      {
         var _loc3_:HotIconUnitInfo = null;
         this._arrayItems = [];
         var _loc1_:Array = TipsResourceReader.instance.hotIconsConfig.getKeys();
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_.length)
         {
            _loc3_ = TipsResourceReader.instance.hotIconsConfig.getValue(_loc1_[_loc2_]);
            if(_loc3_.container == this._hotIconcontainer)
            {
               this.initIcon(_loc3_);
            }
            _loc2_++;
         }
      }
      
      private function initIcon(param1:HotIconUnitInfo) : void
      {
         var _loc2_:MovieClip = null;
         var _loc4_:Sprite = null;
         var _loc5_:Sprite = null;
         var _loc6_:PetIconContainer = null;
         if(!this.handlerbattlePower(param1.appearCondition))
         {
            return;
         }
         if(param1.showPetIconRaceId > 0)
         {
            _loc2_ = MapServiceUtil.getInstance(HOT_ICON_CONTAINER_CLS);
            _loc4_ = _loc2_["petIcon"];
            _loc5_ = _loc4_["container"];
            _loc6_ = new PetIconContainer(param1.showPetIconRaceId,PetIconType.FIGHT,0,0);
            _loc5_.addChild(_loc6_);
         }
         else
         {
            _loc2_ = MapServiceUtil.getInstance(HOT_ICON_DEFAULT_CLS);
         }
         _loc2_.x = param1.x;
         _loc2_.y = param1.y;
         _loc2_.mouseChildren = false;
         _loc2_.buttonMode = true;
         _loc2_.name = param1.showPetIconRaceId.toString();
         TipsManager.getInstance().addTips(_loc2_,param1.tipContent);
         _loc2_.addEventListener(MouseEvent.CLICK,this.onClickIcon);
         _loc2_.visible = false;
         var _loc3_:HotIconItem = new HotIconItem(_loc2_,param1);
         this._arrayItems.push(_loc3_);
         this.addChild(_loc2_);
      }
      
      private function handlerbattlePower(param1:String) : Boolean
      {
         var _loc2_:String = param1.split("=")[1];
         return MapServiceUtil.checkBattlePower(_loc2_);
      }
      
      private function onClickIcon(param1:MouseEvent) : void
      {
         var raceId:int = 0;
         var evt:MouseEvent = param1;
         var targetName:String = evt.target.name;
         var info:HotIconUnitInfo = TipsResourceReader.instance.hotIconsConfig.getValue(targetName);
         if(Boolean(StringUtil.isNullOrEmpty(info.handler)) || Boolean(StringUtil.isNullOrEmpty(info.key)))
         {
            raceId = info.showPetIconRaceId;
            ServiceContainer.tryGetService(IPetCollection,function(param1:IPetCollection, param2:Object):*
            {
               param1.goToGetPet(raceId);
            });
         }
         else
         {
            switch(info.handler)
            {
               case "AddGuideArrow":
                  InteractUtil.addGuideArrowByKey(info.key);
                  break;
               case "LoadScene":
                  MapServiceUtil.jumpScene(info.key);
                  break;
               case "OpenHud":
                  InteractUtil.getService(info.key);
            }
         }
      }
   }
}

