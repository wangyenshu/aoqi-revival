// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common.strategy.panel
{
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.dialog.common.CommonDialogBase;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.data.PetStarGodSlot;
   import mmo.interfaces.stargod.IStarGodService;
   import mmo.play.dialog.InteractUtil;
   
   public class SelectStargodPanel extends CommonDialogBase
   {
      
      private static const URL:String = "library_res/common_res_strategypanel";
      
      private static const CLS:String = "mmo.common.SelectStargodPanel";
      
      private static const COUNT_MATCH:Array = [{
         "count":10,
         "frame":1
      },{
         "count":15,
         "frame":2
      },{
         "count":18,
         "frame":3
      }];
      
      private var _useDefault:Boolean;
      
      private var _stargodSvc:IStarGodService = ServiceContainer.getService(IStarGodService);
      
      private const MAX_COUNT:int = 20;
      
      private var _standByStargods:Vector.<PetStarGodSlot>;
      
      private var _onConfirmCallback:Function;
      
      private var _chooseNum:int;
      
      private var _chooseSlotList:Vector.<PetStarGodSlot>;
      
      private var _extraSlot:PetStarGodSlot;
      
      private var _extraChosenOnly:Boolean = false;
      
      public function SelectStargodPanel(param1:Vector.<PetStarGodSlot>, param2:Function, param3:int = 1, param4:String = "library_res/common_res_strategypanel", param5:String = "mmo.common.SelectStargodPanel")
      {
         super(param4 != "" ? param4 : URL,param5 != "" ? param5 : CLS);
         this._useDefault = param4 == "" && param5 == "";
         this._standByStargods = param1;
         this._onConfirmCallback = param2;
         this._chooseNum = param3;
         this._chooseSlotList = new Vector.<PetStarGodSlot>();
      }
      
      public function addExtraSelectSlot(param1:PetStarGodSlot, param2:Boolean = false) : SelectStargodPanel
      {
         this._extraSlot = param1;
         this._extraChosenOnly = param2;
         this._standByStargods.push(this._extraSlot);
         return this;
      }
      
      override protected function addListeners() : void
      {
         super.addListeners();
         regRegexFunc("spItem_*",this.onClickChooseItem);
         regClickFunc("btnConfirm",this.onClickConfirm);
      }
      
      override protected function removeListeners() : void
      {
         var _loc2_:Sprite = null;
         super.removeListeners();
         var _loc1_:int = 0;
         while(_loc1_ < this.MAX_COUNT)
         {
            _loc2_ = res["spItem_" + _loc1_];
            if(_loc2_ == null)
            {
               return;
            }
            _loc2_.removeEventListener(MouseEvent.MOUSE_DOWN,this.onClickItem);
            _loc1_++;
         }
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
         this.initStargod();
         this.update();
      }
      
      private function initStargod() : void
      {
         var _loc3_:int = 0;
         var _loc4_:Sprite = null;
         var _loc1_:int = int(this._standByStargods.length);
         if(this._useDefault)
         {
            _loc3_ = 0;
            while(_loc3_ <= COUNT_MATCH.length)
            {
               if(_loc3_ == COUNT_MATCH.length)
               {
                  throw new Error("standby stargod list is over range");
               }
               if(_loc1_ <= COUNT_MATCH[_loc3_]["count"])
               {
                  res.gotoAndStop(COUNT_MATCH[_loc3_]["frame"]);
                  break;
               }
               _loc3_++;
            }
         }
         var _loc2_:int = 0;
         while(_loc2_ < this.MAX_COUNT)
         {
            _loc4_ = res["spItem_" + _loc2_];
            if(_loc4_ == null)
            {
               return;
            }
            _loc4_.addEventListener(MouseEvent.MOUSE_DOWN,this.onClickItem);
            if(_loc2_ >= _loc1_)
            {
               _loc4_.visible = false;
            }
            else
            {
               this.setStargodName(_loc4_,this._standByStargods[_loc2_]);
               this.setStargodIcon(_loc4_["container"],this._standByStargods[_loc2_]);
               if(!this.canBeChosen(_loc2_))
               {
                  InteractUtil.interactHelper.applyGrayWithTips(_loc4_);
               }
               else
               {
                  InteractUtil.interactHelper.clearFiltersWithTips(_loc4_);
               }
            }
            _loc2_++;
         }
      }
      
      private function setStargodName(param1:Sprite, param2:PetStarGodSlot) : void
      {
         var _loc3_:TextField = param1["txtStargodName"];
         if(Boolean(_loc3_))
         {
            _loc3_.text = param2.getStarGodItem().name;
         }
      }
      
      private function update() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < this._standByStargods.length)
         {
            if(res["spItem_" + _loc1_] != null)
            {
               res["spItem_" + _loc1_]["spChoose"].visible = this._chooseSlotList.indexOf(this._standByStargods[_loc1_]) != -1;
            }
            _loc1_++;
         }
         if(this._chooseSlotList.length < this._chooseNum)
         {
            InteractUtil.interactHelper.applyGrayWithTips(res["btnConfirm"],"请先选择" + this._chooseNum + "个星神！");
         }
         else
         {
            InteractUtil.interactHelper.clearFiltersWithTips(res["btnConfirm"]);
         }
      }
      
      private function onClickItem(param1:MouseEvent) : void
      {
         var _loc2_:String = param1.currentTarget.name;
         if(_loc2_ != null && _loc2_.split("_")[0] == "spItem")
         {
            this.onClickChooseItem(_loc2_);
         }
      }
      
      private function onClickChooseItem(param1:String) : void
      {
         var _loc2_:int = int(param1.split("_")[1]);
         if(!this.canBeChosen(_loc2_))
         {
            return;
         }
         var _loc3_:int = this._chooseSlotList.indexOf(this._standByStargods[_loc2_]);
         if(_loc3_ != -1)
         {
            this._chooseSlotList.splice(_loc3_,1);
         }
         else
         {
            while(this._chooseSlotList.length >= this._chooseNum)
            {
               this._chooseSlotList.shift();
            }
            this._chooseSlotList.push(this._standByStargods[_loc2_]);
         }
         this.update();
      }
      
      private function onClickConfirm() : void
      {
         close();
         InteractUtil.applyCallback(this._onConfirmCallback,[this._chooseSlotList]);
      }
      
      private function setStargodIcon(param1:*, param2:PetStarGodSlot = null, param3:int = 1) : void
      {
         DisplayUtil.clearContainer(param1);
         TipsManager.getInstance().removeTips(param1);
         if(param2 == null || param2.state != PetStarGodSlot.SS_AVAILABLE)
         {
            return;
         }
         param1.addChild(this._stargodSvc.getStarGod(param2.toString()));
         param1.scaleX = param3;
         param1.scaleY = param3;
      }
      
      private function canBeChosen(param1:int) : Boolean
      {
         return !this._extraChosenOnly || this._standByStargods[param1] == this._extraSlot;
      }
   }
}

