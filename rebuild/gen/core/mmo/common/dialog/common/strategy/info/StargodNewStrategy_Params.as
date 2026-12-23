// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common.strategy.info
{
   import flash.geom.Point;
   import mmo.common.dialog.common.strategy.StargodNew_PutPetStrategy;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.stargod.IStarGodItemService;
   import mmo.interfaces.pet.data.PetStarGodSlot;
   
   public class StargodNewStrategy_Params extends PutPetStrategy_Params
   {
      
      public static const AKA_GOLD:int = -1;
      
      public static const AKA_RED:int = -2;
      
      public static const AKA_RED_LIMITED_ONLY:int = -3;
      
      public static const AS_GOLD:Array = [33,34,35,45,49,51,52,54,61,62,63,64];
      
      public var defaultSlotsCount:int = 4;
      
      public var changeCount:int = 1;
      
      public var maxSlotsCount:int = 8;
      
      public var iconScale:Number = 1;
      
      public var recScale:Number = 0.5;
      
      public var customizeScale:Number = 0.5;
      
      public var standByStargodIdList:Array = [AKA_GOLD];
      
      public var standByStargodLevel:int = 6;
      
      public var equipAllRecommend:Boolean = false;
      
      public var equipAllRecommendRed:Boolean = false;
      
      public var recommendKeepRed:Boolean = false;
      
      public var forbiddenReplace:Boolean = false;
      
      public var needCheckFullGold:Boolean = true;
      
      public var isFullGoldFunction:Function = null;
      
      public var customizeFunction:Function = null;
      
      public var banRed:Boolean = true;
      
      public var chooseUrl:String = "";
      
      public var chooseCls:String = "";
      
      public var positions:Object = {
         3:[new Point(0,1),new Point(-0.5,-1),new Point(0.5,-1)],
         4:[new Point(-1,1),new Point(-1,-1),new Point(1,-1),new Point(1,1)],
         6:[new Point(-1,1),new Point(-1.5,0),new Point(-1,-1),new Point(1,-1),new Point(1.5,0),new Point(1,1)]
      };
      
      public var doNotCheckOpen:Boolean = false;
      
      public var soloReplaceFunc:Function = null;
      
      public var afterReplaceFunc:Function = null;
      
      public var customizeShownId:Array = [];
      
      public var customizeShownLevel:int = 6;
      
      public var dynamicCustomizeFunc:Function = null;
      
      public var hideSlotsIfNoPet:Boolean = false;
      
      public var redChosenOnly:Boolean = false;
      
      public var banChoiceIds:Array = [];
      
      public var banChangeableIds:Array = [79,80];
      
      public var recShownRed:Boolean = false;
      
      public var absorbMode:Boolean = false;
      
      public var changeableAvailable:Boolean = false;
      
      public var jumpFrameIgnoreChangeable:Boolean = true;
      
      public var changeableSkipChoose:Boolean = false;
      
      public function StargodNewStrategy_Params()
      {
         super();
      }
      
      public function get standByStargods() : Vector.<PetStarGodSlot>
      {
         var _loc1_:String = "";
         var _loc2_:int = 0;
         while(_loc2_ < this.standByStargodIdListAfterFilter.length)
         {
            _loc1_ += _loc1_ == "" ? "" : "#";
            _loc1_ += this.standByStargodIdListAfterFilter[_loc2_] + ":" + this.standByStargodLevel;
            _loc2_++;
         }
         return PetStarGodSlot.valuesOf(_loc1_);
      }
      
      public function get standByStargodIdListAfterFilter() : Array
      {
         var _loc2_:int = 0;
         var _loc1_:Array = this.standByStargodIdList.concat();
         if(_loc1_.indexOf(StargodNewStrategy_Params.AKA_GOLD) != -1)
         {
            _loc1_.splice(_loc1_.indexOf(StargodNewStrategy_Params.AKA_GOLD),1);
            _loc1_ = _loc1_.concat(IStarGodItemService(ServiceContainer.getService(IStarGodItemService)).GOD_JOB_PET_STARGOD_IDS.concat());
         }
         if(_loc1_.indexOf(StargodNewStrategy_Params.AKA_RED) != -1)
         {
            _loc1_.splice(_loc1_.indexOf(StargodNewStrategy_Params.AKA_RED),1);
            _loc1_ = _loc1_.concat(IStarGodItemService(ServiceContainer.getService(IStarGodItemService)).RED_STARGOD_IDS.concat());
         }
         if(_loc1_.indexOf(StargodNewStrategy_Params.AKA_RED_LIMITED_ONLY) != -1)
         {
            _loc1_.splice(_loc1_.indexOf(StargodNewStrategy_Params.AKA_RED_LIMITED_ONLY),1);
            _loc1_ = _loc1_.concat(IStarGodItemService(ServiceContainer.getService(IStarGodItemService)).RED_STARGOD_LIMITED_IDS.concat());
         }
         if(this.banChoiceIds == null)
         {
            return _loc1_;
         }
         for each(_loc2_ in this.banChoiceIds)
         {
            if(_loc1_.indexOf(_loc2_) != -1)
            {
               _loc1_.splice(_loc1_.indexOf(_loc2_),1);
            }
         }
         for each(_loc2_ in this.banChangeableIds)
         {
            if(_loc1_.indexOf(_loc2_) != -1)
            {
               _loc1_.splice(_loc1_.indexOf(_loc2_),1);
            }
         }
         return _loc1_;
      }
      
      public function get customizeShownStargods() : Vector.<PetStarGodSlot>
      {
         var _loc1_:String = "";
         var _loc2_:int = 0;
         while(_loc2_ < this.customizeShownId.length)
         {
            _loc1_ += _loc1_ == "" ? "" : "#";
            _loc1_ += this.customizeShownId[_loc2_] + ":" + this.customizeShownLevel;
            _loc2_++;
         }
         return PetStarGodSlot.valuesOf(_loc1_);
      }
      
      override public function get interfacesCls() : Class
      {
         return StargodNew_PutPetStrategy;
      }
   }
}

