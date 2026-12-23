// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battlebarrage
{
   import flash.display.Sprite;
   import flash.media.Sound;
   import flash.system.ApplicationDomain;
   import mmo.common.DateUtil;
   import mmo.common.DisplayUtil;
   import mmo.common.loader.LoadResUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.material.battlebarrage.BattleBarrage;
   import mmo.interfaces.material.battlebarrage.BattleBarrageIconType;
   
   internal class BattleBarrageEffectTips
   {
      
      private var _res:Sprite;
      
      private var _barrage:BattleBarrage;
      
      private var _index:int;
      
      private var _svc:BattleBarrageService;
      
      private var _domain:ApplicationDomain;
      
      private var _avatarService:IAvatarService = ServiceContainer.getService(IAvatarService);
      
      private var _timestamp:Number;
      
      private var _isStopCV:Boolean;
      
      public function BattleBarrageEffectTips(param1:Sprite, param2:BattleBarrageService, param3:ApplicationDomain)
      {
         super();
         this._res = param1;
         this._res.mouseChildren = false;
         this._res.mouseEnabled = false;
         this._svc = param2;
         this._domain = param3;
      }
      
      public function show(param1:BattleBarrage, param2:int) : void
      {
         var _loc3_:Boolean = this._barrage != param1 || param2 != this._index;
         if(this._res.visible && !_loc3_)
         {
            return;
         }
         this._barrage = param1;
         this._index = param2;
         if(_loc3_)
         {
            this.setEffect();
         }
         this.playCV();
         this._res.visible = true;
      }
      
      private function playCV() : void
      {
         var timestamp:Number = NaN;
         var callback:Function = null;
         if(this._barrage.hasCV)
         {
            this._isStopCV = false;
            this._timestamp = DateUtil.getServerTimeInMS();
            timestamp = this._timestamp;
            callback = function(param1:Sound):void
            {
               if(_isStopCV)
               {
                  return;
               }
               if(timestamp < _timestamp)
               {
                  return;
               }
               _svc.playCV(_barrage,_index,_domain);
            };
            LoadResUtil.loadRes(this._barrage.getCVUrl(),"",callback,this._domain,false);
         }
      }
      
      private function setEffect() : void
      {
         var barrageRes:Sprite = null;
         var afterLoad:Function = null;
         afterLoad = function():void
         {
            if(barrageRes == null)
            {
               return;
            }
            var _loc1_:Sprite = barrageRes.getChildByName("view") as Sprite;
            var _loc2_:Sprite = _loc1_.getChildByName("spHeadIcon") as Sprite;
            var _loc3_:Sprite = _avatarService.getHeadIcon(null,null,50,true,false,true,true);
            _loc2_.addChild(_loc3_);
         };
         DisplayUtil.clearContainer(this._res["mc"]["mcContent"]);
         barrageRes = this._svc.getBarrageRes(BattleBarrageIconType.BATTLE,this._barrage.id,this._index,0,0,this._domain,true,afterLoad);
         this._res["mc"]["mcContent"].addChild(barrageRes);
         this._res["mc"].gotoAndPlay(1);
      }
      
      public function hide() : void
      {
         this._res.visible = false;
         this._isStopCV = true;
         this._svc.stopCV();
      }
      
      public function dispose() : void
      {
         this._isStopCV = true;
         this._svc.stopCV();
         this._domain = null;
      }
   }
}

