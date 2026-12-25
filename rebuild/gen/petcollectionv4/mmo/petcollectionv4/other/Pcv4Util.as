// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.other
{
   import com.fairygui.GComponent;
   import flash.display.Sprite;
   import mmo.common.DisplayUtil;
   import mmo.common.helper.ActUtil;
   import mmo.interfaces.ideal.pet.IIdealPetService;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.play.dialog.InteractUtil;
   import mmo.play.globalfunctions.forSvc;
   
   public class Pcv4Util
   {
      
      public function Pcv4Util()
      {
         super();
      }
      
      public static function calMaxBattlePower(param1:PetDictionaryDataItem) : int
      {
         var _loc2_:IIdealPetService = forSvc(IIdealPetService);
         if(!_loc2_.hasConfig(param1.raceId))
         {
            return 0;
         }
         return _loc2_.getHypotheticalPetBySetId(param1.raceId,2).petBuild.battlePower;
      }
      
      public static function getEvolLink(param1:int) : Array
      {
         var _loc2_:IPetDataService = forSvc(IPetDataService);
         return _loc2_.getPetOrderEvoLink(param1);
      }
      
      public static function setPetIcon(param1:GComponent, param2:int) : void
      {
         DisplayUtil.clearContainer(param1);
         var _loc3_:GComponent = new GComponent(new PetIconContainer(param2,PetIconType.FANG,0,0));
         var _loc4_:Number = Math.min(param1.width / 60,param1.height / 60);
         _loc3_.setScale(_loc4_,_loc4_);
         _loc3_.setXY(param1.width / 2,param1.height / 2);
         param1.addChild(_loc3_);
      }
      
      public static function setPetIconRound(param1:GComponent, param2:int) : void
      {
         DisplayUtil.clearContainer(param1);
         var _loc3_:GComponent = new GComponent(new PetIconContainer(param2,PetIconType.FIGHT,0,0,true,false,1,null,true,null,false));
         var _loc4_:Number = Math.min(param1.width / 60,param1.height / 60);
         _loc3_.setScale(_loc4_,_loc4_);
         _loc3_.setXY(param1.width / 2,param1.height / 2);
         param1.addChild(_loc3_);
      }
      
      public static function setPetIconLarge(param1:GComponent, param2:int) : void
      {
         DisplayUtil.clearContainer(param1);
         var _loc3_:GComponent = new GComponent(new PetIconContainer(param2,PetIconType.LARGE,0,0));
         var _loc4_:Number = 640 / 560;
         _loc3_.setScale(_loc4_,_loc4_);
         _loc3_.setXY(param1.width / 2,param1.height * 9 / 10);
         param1.addChild(_loc3_);
      }
      
      public static function isRevealed(param1:int) : Boolean
      {
         return ActUtil.petDictionaryDataService.getDataItemByRaceId(param1) != null;
      }
      
      public static function setAttributeIcon(param1:GComponent, param2:int) : void
      {
         var _loc3_:Sprite = new Sprite();
         var _loc4_:Number = Math.min(param1.width,param1.height);
         var _loc5_:Number = _loc4_ / 40 * 1.2;
         ActUtil.interactHelper.addAttribute(_loc3_,param2,40,40,null,true,false);
         _loc3_.scaleX = _loc3_.scaleY = _loc5_;
         _loc3_.x = -2 * _loc5_;
         _loc3_.y = -3 * _loc5_;
         DisplayUtil.clearContainer(param1);
         param1.addChild(new GComponent(_loc3_));
      }
      
      public static function setJobIcon(param1:GComponent, param2:Array, param3:Array) : void
      {
         var _loc4_:Sprite = new Sprite();
         var _loc5_:Number = Math.min(param1.width,param1.height);
         var _loc6_:Number = _loc5_ / 36;
         InteractUtil.interactHelper.addJob(_loc4_,param2,param3,_loc6_);
         _loc4_.x = 5 * _loc6_;
         _loc4_.y = 4 * _loc6_;
         DisplayUtil.clearContainer(param1);
         param1.addChild(new GComponent(_loc4_));
      }
   }
}

