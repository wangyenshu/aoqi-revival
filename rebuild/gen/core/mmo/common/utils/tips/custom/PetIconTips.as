// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.custom
{
   import flash.display.Sprite;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.config.ConfigReader;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.changepetskin.IPetSkin;
   import mmo.interfaces.changepetskin.IPetSkinFusionPoster;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.peticon.PetIconBgContainer;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.interfaces.tips.ITips;
   
   public class PetIconTips extends Sprite implements ITips
   {
      
      private var _res:Sprite;
      
      public function PetIconTips()
      {
         super();
      }
      
      public function callBack(param1:Object, param2:Sprite = null) : void
      {
         this._res = param2;
         this.addChild(this._res);
         this._res.mouseEnabled = false;
         this._res.mouseChildren = false;
         var _loc3_:int = int(param1["raceId"]);
         var _loc4_:Boolean = Boolean(param1["poster"]);
         DisplayUtil.clearContainer(this._res["spPetIcon"]);
         var _loc5_:Sprite = _loc4_ ? new PetIconBgContainer(_loc3_) : new PetIconContainer(_loc3_,PetIconType.LARGE,0,0);
         this._res["spPetIcon"].x = _loc4_ ? 474 : 480;
         this._res["spPetIcon"].y = _loc4_ ? 447 : 460;
         this._res["spPetIcon"].addChild(_loc5_);
         this.setSkinRange(_loc3_,_loc4_);
         this.setFusionPoster(_loc4_,_loc3_);
         this.setDebugIdentify(_loc3_,_loc4_);
      }
      
      internal function setSkinRange(param1:int, param2:Boolean) : void
      {
         var _loc8_:int = 0;
         var _loc9_:String = null;
         var _loc10_:int = 0;
         var _loc11_:String = null;
         var _loc3_:TextField = this._res["txtSkinRange"];
         var _loc4_:IChangePetSkinService = ServiceContainer.getService(IChangePetSkinService);
         var _loc5_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
         if(param2 || !_loc5_.getDataItemByRaceId(param1).isSkin())
         {
            _loc3_.text = "";
            return;
         }
         var _loc6_:Array = _loc4_.getSuitableRaceIdBySkinId(param1).sort(Array.NUMERIC);
         var _loc7_:Array = [];
         for each(_loc8_ in _loc6_)
         {
            _loc11_ = _loc5_.getDataItemByRaceId(_loc8_).orgName;
            if(_loc7_.indexOf(_loc11_) == -1)
            {
               _loc7_.push(_loc11_);
            }
         }
         _loc9_ = _loc5_.getDataItemByRaceId(param1).orgName + "\n该皮肤适用于:\n-" + _loc7_.join("\n-");
         _loc10_ = int(_loc4_.getXChangeableDependentId(param1));
         if(_loc10_ > 0)
         {
            _loc9_ += "\n<font color=\'#FFFF00\'>该炫彩皮肤需拥有" + _loc5_.getDataItemByRaceId(_loc4_.getRaceIdByGroupId(_loc10_)).orgName + "皮肤后才可使用</font>";
         }
         _loc3_.htmlText = _loc9_;
         _loc3_.height = _loc3_.textHeight + 50;
         _loc3_.y = 560 - _loc3_.height;
      }
      
      internal function setFusionPoster(param1:Boolean, param2:int) : void
      {
         var nameArr:Array = null;
         var isPoster:Boolean = param1;
         var raceId:int = param2;
         var tf:TextField = this._res["txtFusionRequire"];
         var skinSvc:IChangePetSkinService = ServiceContainer.getService(IChangePetSkinService);
         var fusionPoster:IPetSkinFusionPoster = skinSvc.getFusionPoster(raceId);
         if(isPoster && fusionPoster != null && fusionPoster.fusion.raceId == raceId)
         {
            nameArr = [];
            fusionPoster.members.forEach(function(param1:IPetSkin, ... rest):void
            {
               nameArr.push(param1.dicData.orgName);
            });
            tf.text = "集齐以下其中" + fusionPoster.fuseAtLeast + "个皮肤即可解锁该多人海报：\n" + nameArr.join("、");
            return;
         }
         tf.text = "";
      }
      
      internal function setDebugIdentify(param1:int, param2:Boolean) : void
      {
         if(!ConfigReader.instance.debug)
         {
            return;
         }
         var _loc3_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
         var _loc4_:PetDictionaryDataItem = _loc3_.getDataItemByRaceId(param1);
         var _loc5_:Array = [];
         _loc5_.push(param1.toString());
         _loc5_.push(param2 ? "海报" : "立绘");
         _loc5_.push("----------");
         if(_loc4_ == null)
         {
            _loc5_.push("info未配置");
         }
         else
         {
            _loc5_.push(_loc4_.orgName);
            _loc5_.push(_loc4_.isSkin() ? "皮肤" : "精灵");
         }
         var _loc6_:TextField = new TextField();
         _loc6_.text = _loc5_.join("\n");
         _loc6_.width = 150;
         _loc6_.y = 400;
         _loc6_.textColor = 16777215;
         this._res.addChild(_loc6_);
      }
   }
}

