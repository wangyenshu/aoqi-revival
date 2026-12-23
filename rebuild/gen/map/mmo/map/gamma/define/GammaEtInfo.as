// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.gamma.define
{
   import com.adobe.utils.StringUtil;
   import flash.display.InteractiveObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.system.ApplicationDomain;
   import mmo.common.helper.ActUtil;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.utils.tips.TipsManager;
   
   public class GammaEtInfo
   {
      
      private var _name:String;
      
      private var _file:String;
      
      private var _cls:String;
      
      private var _sceneName:String;
      
      private var _point:Point;
      
      private var _tips:String;
      
      public var newPointStr:String;
      
      public var newTips:String;
      
      private var _startTime:String;
      
      private var _contaienr:Sprite;
      
      private var _clickHandleCallBack:Function;
      
      private var _res:InteractiveObject;
      
      public function GammaEtInfo(param1:XML, param2:String)
      {
         super();
         this._name = param1.@name;
         this._file = param1.@file;
         this._cls = param1.@cls;
         var _loc3_:String = param1.@point;
         this.parsePoint(_loc3_);
         this._tips = param1.@tips;
         this._sceneName = param2;
         if(param1.@startTime != undefined)
         {
            this._startTime = param1.@startTime;
         }
      }
      
      private function parsePoint(param1:String) : void
      {
         var _loc2_:int = parseInt(param1.split(",")[0]);
         var _loc3_:int = parseInt(param1.split(",")[1]);
         this._point = new Point(_loc2_,_loc3_);
      }
      
      public function clearNewInfo() : void
      {
         this.newPointStr = "";
         this.newTips = "";
      }
      
      public function get startTime() : String
      {
         return this._startTime;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get pointString() : String
      {
         return this._point.x + "," + this._point.y;
      }
      
      public function get tips() : String
      {
         return this._tips;
      }
      
      public function getShowTips() : String
      {
         if(this.newTips != "")
         {
            return this.newTips;
         }
         return this._tips;
      }
      
      public function get sceneName() : String
      {
         return this._sceneName;
      }
      
      public function loadAndAddSceneObject(param1:Function, param2:Sprite, param3:ApplicationDomain) : void
      {
         this._contaienr = param2;
         this._clickHandleCallBack = param1;
         LoadResUtil.loadRes(this._file,this._cls,this.onGetRes,param3,false);
      }
      
      public function get view() : InteractiveObject
      {
         return this._res;
      }
      
      public function setNewTips(param1:String) : void
      {
         this.newTips = param1;
         TipsManager.getInstance().removeTips(this._res);
         TipsManager.getInstance().addTips(this._res,this.newTips);
      }
      
      private function checkNewInfo() : void
      {
         if(this.newPointStr != "")
         {
            this.parsePoint(this.newPointStr);
         }
         if(this.newTips != "")
         {
            this._tips = this.newTips;
         }
      }
      
      private function onGetRes(param1:InteractiveObject) : void
      {
         this.checkNewInfo();
         this._res = param1;
         param1.x = this._point.x;
         param1.y = this._point.y;
         param1.name = this._name;
         if(!StringUtil.isNullOrEmpty(this._tips))
         {
            TipsManager.getInstance().addTips(param1,this._tips);
         }
         this._contaienr.addChild(param1);
         param1.addEventListener(MouseEvent.CLICK,this.onClickSceneObject);
      }
      
      private function onClickSceneObject(param1:MouseEvent) : void
      {
         ActUtil.applyCallback(this._clickHandleCallBack,[this]);
      }
   }
}

