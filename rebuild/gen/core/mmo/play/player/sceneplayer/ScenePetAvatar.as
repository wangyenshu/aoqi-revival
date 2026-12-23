// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.sceneplayer
{
   import flash.display.Sprite;
   import flash.geom.Point;
   import flash.utils.Dictionary;
   import flash.utils.getDefinitionByName;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.SkinPosInfo;
   import mmo.interfaces.avatar.skininfo.SkinInfoFactory;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.clothes.Clothes;
   import mmo.interfaces.material.clothes.ClothesParts;
   import mmo.interfaces.material.clothes.ClothesSideTypes;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.material.clothes.UserClothes;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetClothesMap;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.data.PetRareType;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.player.dressily.Dressily;
   import mmo.play.player.dressily.IDressily;
   import mmo.play.player.movable.IMovable;
   import mmo.play.player.sceneplayer.observer.ActionObserver;
   import mmo.play.player.talkable.ITalkable;
   
   public class ScenePetAvatar extends Player implements IMovable, IDressily, ITalkable
   {
      
      private var _faceId:int;
      
      private var foreGround:Sprite = new Sprite();
      
      private var petGround:Sprite = new Sprite();
      
      private var backGround:Sprite = new Sprite();
      
      public function ScenePetAvatar(param1:int, param2:Boolean = false, param3:Boolean = true)
      {
         var _loc7_:Boolean = false;
         var _loc8_:Boolean = false;
         var _loc9_:Boolean = false;
         var _loc10_:Boolean = false;
         super("",true,true);
         this._faceId = param1;
         this.addChild(this.backGround);
         this.addChild(this.petGround);
         this.addChild(this.foreGround);
         var _loc4_:IDressily = this.getDressily(this,null);
         this.setDressily(_loc4_);
         this.avatarOffset = new Point(0,-25);
         this.registerObserver(new ActionObserver(_loc4_));
         this.setPetView();
         var _loc5_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService) as IPetDictionaryDataService;
         var _loc6_:PetDictionaryDataItem = _loc5_.getDataItemByRaceId(param1);
         if(_loc6_.rare == PetRareType.RARE)
         {
            _loc8_ = true;
         }
         if(_loc6_.rare == PetRareType.BOSS)
         {
            _loc7_ = true;
         }
         if(_loc6_.rare == PetRareType.GOD_PET)
         {
            _loc9_ = true;
         }
         var _loc11_:Array = [214,230,233,236,248];
         if(_loc11_.indexOf(param1) != -1)
         {
            _loc10_ = true;
         }
         if(param3)
         {
            this.setEffect(_loc9_,_loc7_,_loc8_,param2,_loc10_);
         }
      }
      
      private function setEffect(param1:Boolean, param2:Boolean, param3:Boolean, param4:Boolean, param5:Boolean) : void
      {
         if(param1)
         {
            this.setBossEffect();
         }
         else if(param3)
         {
            this.setRareEffect();
         }
         else if(param5)
         {
            this.setAoYunPetEffect();
         }
         if(param4)
         {
            this.setKingEffect();
         }
      }
      
      private function setBossEffect() : void
      {
         var url:String = "peteffect/peteffect_boss";
         ResScheduler.getResource(url,function(param1:Sprite):*
         {
            var _loc2_:Sprite = param1;
            backGround.addChild(_loc2_);
         },"mmo.peteffect.Effect_boss_foreground");
      }
      
      private function setRareEffect() : void
      {
         var url:String = "peteffect/peteffect_rare";
         ResScheduler.getResource(url,function(param1:Sprite):*
         {
            var _loc2_:Sprite = param1;
            foreGround.addChild(_loc2_);
         },"mmo.peteffect.Effect_rare");
      }
      
      private function setKingEffect() : void
      {
         var url:String = "peteffect/peteffect_king";
         ResScheduler.getResource(url,function(param1:Sprite):*
         {
            var _loc2_:Sprite = param1;
            foreGround.addChild(_loc2_);
            var _loc3_:Class = getDefinitionByName("mmo.peteffect.Effect_king_background") as Class;
            var _loc4_:Sprite = new _loc3_();
            backGround.addChild(_loc4_);
         },"mmo.peteffect.Effect_king_foreground");
      }
      
      private function setAoYunPetEffect() : void
      {
         var url:String = "peteffect/peteffect_aoyunpet";
         ResScheduler.getResource(url,function(param1:Sprite):*
         {
            var _loc2_:Sprite = param1;
            backGround.addChild(_loc2_);
         },"mmo.peteffect.Effect_aoyunpet");
      }
      
      public function get faceId() : int
      {
         return this._faceId;
      }
      
      override public function dispose() : void
      {
         this.setStrategy(null);
         super.dispose();
      }
      
      protected function setPetView() : void
      {
         var _loc6_:IPetDictionaryDataService = null;
         var _loc7_:String = null;
         var _loc8_:String = null;
         var _loc1_:IClothesService = ServiceContainer.getService("ClothesService") as IClothesService;
         var _loc2_:int = int(PetClothesMap.getClothesId(this._faceId));
         if(_loc2_ <= 0)
         {
            _loc2_ = 20068;
         }
         var _loc3_:Clothes = _loc1_.getClothesDataById(_loc2_);
         if(_loc3_ == null)
         {
            _loc6_ = ServiceContainer.getService(IPetDictionaryDataService);
            _loc7_ = _loc6_.getDataItemByRaceId(this._faceId).orgName;
            _loc3_ = new Clothes(_loc2_,_loc7_,0,0,false,false);
            _loc8_ = "a" + String("00000" + _loc2_).substr(-6);
            _loc3_.parts = [new ClothesParts(_loc8_ + "0",SkinPosInfo.QI_CHONG__QIAN,SkinInfoFactory.SCENE_PET_STAND_MOVIE,ClothesSideTypes.TWO,"4444444455555555")];
            _loc3_.fileName = _loc8_;
         }
         var _loc4_:AvatarInfo = new AvatarInfo();
         var _loc5_:UserClothes = new UserClothes(_loc3_,1);
         _loc4_.setAvatarInfoWithItemList([_loc5_]);
         this.setAvatar(_loc4_);
      }
      
      protected function getDressily(param1:Sprite, param2:Dictionary) : IDressily
      {
         var _loc3_:AvatarInfo = new AvatarInfo();
         _loc3_.setAvatarInfoWithString("10145");
         var _loc4_:IDressily = new Dressily(param2,_loc3_);
         this.petGround.addChild(_loc4_.avatarSprite);
         return _loc4_;
      }
   }
}

