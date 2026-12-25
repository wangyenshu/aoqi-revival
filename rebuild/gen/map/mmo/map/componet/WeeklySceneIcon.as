// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): a place an area adds to its picture (光明坛 in 召唤师大陆) loads its icon into the map's own domain: the live loader's SceneDomain.domain, which it named, is an empty shell in the 2014 client (it threw, and the area did not open).
package mmo.map.componet
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import mmo.common.DisplayUtil;
   import mmo.common.helper.ActUtil;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.loader.SceneDomain;
   import mmo.map.config.MapServiceConfig;
   import mmo.map.panel.MapServiceUtil;
   
   public class WeeklySceneIcon
   {
      
      private var _view:MovieClip;
      
      private var _sceneName:String;
      
      private var _sceneDesc:String;
      
      private var _point:Point;
      
      private var _size:Number;
      
      public function WeeklySceneIcon(param1:MovieClip, param2:String, param3:String, param4:Point, param5:Number = 0)
      {
         super();
         this._view = param1;
         this._sceneName = param2;
         this._sceneDesc = param3;
         this._point = param4;
         this._size = param5;
         this.init();
      }
      
      public function dispose() : void
      {
         this._view = null;
      }
      
      public function setShowSceneNameState(param1:Boolean) : void
      {
         ActUtil.setVisible(this._view["mc"]["spName"],param1);
      }
      
      private function init() : void
      {
         this._view.x = this._point.x;
         this._view.y = this._point.y;
         this._view.mouseChildren = false;
         this._view.buttonMode = true;
         var _loc1_:String = MapServiceConfig.weeklyhotscene.replace("#name#",this._sceneName);
         this._view.name = _loc1_;
         TipsManager.getInstance().removeTips(this._view);
         TipsManager.getInstance().addTips(this._view,this._sceneDesc);
         this._view.mouseChildren = false;
         this._view.buttonMode = true;
         this._view.addEventListener(MouseEvent.CLICK,this.onButtonClick);
         this._view.addEventListener(MouseEvent.ROLL_OVER,this.onRollOverFun);
         this._view.addEventListener(MouseEvent.ROLL_OUT,this.onRollOutFun);
         this.setWeeklySceneText(this._view["mc"]);
         this.loadWeeklySceneIcon(this._view["mc"]);
      }
      
      private function setWeeklySceneText(param1:Sprite) : void
      {
         if(param1 == null)
         {
            return;
         }
         ActUtil.setText(param1["spName"]["txtName"],this._sceneDesc);
      }
      
      private function loadWeeklySceneIcon(param1:Sprite) : void
      {
         var spIconCon:Sprite = null;
         var spMc:Sprite = param1;
         if(spMc == null)
         {
            return;
         }
         spIconCon = spMc["icon"];
         LoadResUtil.loadRes("map/sceneicons/icon_" + this._sceneName,"mmo.map.tips.IconType_" + this._sceneName,function(param1:Sprite):*
         {
            var _loc2_:Number = NaN;
            var _loc3_:Number = NaN;
            if(spIconCon)
            {
               DisplayUtil.clearContainer(spIconCon);
               if(_size > 0)
               {
                  _loc2_ = Math.max(param1.width,param1.height);
                  if(_loc2_ < _size)
                  {
                     param1.scaleX *= _size / _loc2_;
                     param1.scaleY *= _size / _loc2_;
                  }
                  else
                  {
                     _loc3_ = Math.min(param1.width,param1.height);
                     if(_loc3_ > _size)
                     {
                        param1.scaleX *= _size / _loc3_;
                        param1.scaleY *= _size / _loc3_;
                     }
                  }
               }
               spIconCon.addChild(param1);
            }
         },MapServiceUtil.resDomain,false);
      }
      
      private function onButtonClick(param1:MouseEvent) : void
      {
         MapServiceUtil.jumpScene(this._sceneName);
      }
      
      private function onRollOverFun(param1:MouseEvent) : void
      {
         this._view.gotoAndPlay(2);
      }
      
      private function onRollOutFun(param1:MouseEvent) : void
      {
         this._view.gotoAndPlay(7);
      }
      
      public function get view() : MovieClip
      {
         return this._view;
      }
      
      public function get sceneName() : String
      {
         return this._sceneName;
      }
   }
}

