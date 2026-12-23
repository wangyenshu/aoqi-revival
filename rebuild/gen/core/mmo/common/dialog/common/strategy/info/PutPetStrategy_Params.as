// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common.strategy.info
{
   import flash.system.ApplicationDomain;
   import mmo.common.AlignType;
   import mmo.common.dialog.common.strategy.DialogStrategyParams;
   import mmo.common.dialog.common.strategy.PutPetStrategy;
   import mmo.common.dialog.common.strategy.StrategyNameSpace;
   import mmo.interfaces.pet.peticon.PetIconType;
   
   use namespace StrategyNameSpace;
   
   public class PutPetStrategy_Params extends DialogStrategyParams
   {
      
      public var confirmFunc:Function;
      
      public var filterFunc:Function;
      
      public var noPetFuc:Function;
      
      public var targetChoosePets:Array;
      
      public var needAutoAddSkinRaceId:Boolean = true;
      
      public var needAutoAddMultipleFormRaceId:Boolean = true;
      
      public var choosePetPanelUrl:String;
      
      public var choosePetPanelCls:String;
      
      public var chooseAlignType:int;
      
      public var chooseInitFunc:Function;
      
      public var chooseDomain:ApplicationDomain;
      
      public var petIconType:int;
      
      public var iconWeight:Number;
      
      public var iconHeight:Number;
      
      private var _onChoosePetChangedFuncs:Vector.<Function> = new Vector.<Function>();
      
      public var bTopFilterFuncEffect:Boolean;
      
      StrategyNameSpace var topFilterFunc:Function;
      
      public var petContainer:*;
      
      public var choosePetAcceptFunc:Function;
      
      public function PutPetStrategy_Params()
      {
         super();
         this.choosePetPanelUrl = "";
         this.choosePetPanelCls = "";
         this.chooseAlignType = AlignType.MIDDLE_CENTER;
         this.confirmFunc = null;
         this.noPetFuc = null;
         this.filterFunc = null;
         this.bTopFilterFuncEffect = true;
         this.targetChoosePets = null;
         this.petIconType = PetIconType.LARGE;
         this.iconWeight = 0;
         this.iconHeight = 0;
         this.petContainer = null;
      }
      
      public function addOnChoosePetChangedFunc(param1:Function) : void
      {
         if(param1 != null && this._onChoosePetChangedFuncs.indexOf(param1) == -1)
         {
            this._onChoosePetChangedFuncs.push(param1);
         }
      }
      
      public function removeOnChoosePetChangedFunc(param1:Function) : void
      {
         var _loc2_:int = 0;
         if(param1 != null && this._onChoosePetChangedFuncs.indexOf(param1) != -1)
         {
            _loc2_ = this._onChoosePetChangedFuncs.indexOf(param1);
            this._onChoosePetChangedFuncs.splice(_loc2_,1);
         }
      }
      
      StrategyNameSpace function applyEveryPetChangedFuns(param1:* = null, param2:* = null) : void
      {
         var _loc3_:Function = null;
         for each(_loc3_ in this._onChoosePetChangedFuncs)
         {
            if(_loc3_ != null)
            {
               _loc3_.apply(param1,param2);
            }
         }
      }
      
      override public function get interfacesCls() : Class
      {
         return PutPetStrategy;
      }
   }
}

