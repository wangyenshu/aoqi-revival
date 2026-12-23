// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.dialog
{
   import flash.system.ApplicationDomain;
   import mmo.common.AlignType;
   import mmo.common.ProgressFullSprite;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.robot.data.IRobotDataService;
   import mmo.play.dialog.tip.TipsPanelBase;
   
   public class EasyTipPanel
   {
      
      private static const PARAM_KEYS:Array = ["txt","sp","mc","btn","tiredTip","diamond","gold"];
      
      private var _url:String;
      
      private var _cls:String;
      
      private var _domain:ApplicationDomain;
      
      private var _tipsPanelBase:TipsPanelBase;
      
      private var _frame:int;
      
      private var _okCallback:Function;
      
      private var _cancelCallback:Function;
      
      private var _diamond:int;
      
      private var _gold:int;
      
      private var _extParams:Object;
      
      public function EasyTipPanel(param1:String, param2:String, param3:ApplicationDomain = null)
      {
         super();
         this._url = param1;
         this._cls = param2;
         this._domain = param3;
         this._tipsPanelBase = new TipsPanelBase();
      }
      
      public function get tipsPanelBase() : TipsPanelBase
      {
         return this._tipsPanelBase;
      }
      
      public function show(param1:int, param2:Object = null, param3:Function = null, param4:Function = null) : void
      {
         var _loc6_:String = null;
         var _loc7_:int = 0;
         this._frame = param1;
         this._okCallback = param3;
         this._cancelCallback = param4;
         this._extParams = param2;
         if(this._extParams != null && this._extParams.diamond != null)
         {
            this._diamond = this._extParams.diamond;
         }
         if(this._extParams != null && this._extParams.gold != null)
         {
            this._gold = this._extParams.gold;
         }
         var _loc5_:Array = [this._tipsPanelBase.setText,this._tipsPanelBase.setArtNum,this._tipsPanelBase.setFrame,this._tipsPanelBase.setUserFunction,this._tipsPanelBase.attachTiredTip];
         this._tipsPanelBase.setProp(this._frame,this._okCallback,this._cancelCallback,null,this._gold,this._diamond);
         if(this._extParams != null)
         {
            for(_loc6_ in this._extParams)
            {
               _loc7_ = 0;
               while(_loc7_ < _loc5_.length)
               {
                  if(_loc6_.indexOf(PARAM_KEYS[_loc7_]) == 0)
                  {
                     if(_loc5_[_loc7_].length == 1)
                     {
                        _loc5_[_loc7_](this._extParams[_loc6_]);
                     }
                     else
                     {
                        _loc5_[_loc7_](_loc6_,this._extParams[_loc6_]);
                     }
                     break;
                  }
                  _loc7_++;
               }
            }
         }
         this._tipsPanelBase.setUserFunction("btnVipPetHouse",this.onVipPetHouse);
         if(this._domain == null)
         {
            this._tipsPanelBase.showPanel(this._url,this._cls,true,AlignType.NONE);
         }
         else
         {
            this._tipsPanelBase.showAutoPanelByDomain(this._url,this._cls,this._domain);
         }
      }
      
      private function onVipPetHouse() : void
      {
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(IRobotDataService,function(param1:IRobotDataService, param2:Object):*
         {
            ProgressFullSprite.close();
            param1.vipWarehouseWithTipPanel();
         });
      }
   }
}

