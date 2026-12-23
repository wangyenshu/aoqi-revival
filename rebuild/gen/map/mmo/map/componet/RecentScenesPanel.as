// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the recent places the live loader's ConfigReader keeps are kept by mmo.revival.ConfigCompat (the 2014 ConfigReader has none).
package mmo.map.componet
{
   import flash.display.DisplayObject;
   import mmo.revival.ConfigCompat;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.config.ConfigReader;
   import mmo.loader.error.HttpCollectClientLogService;
   import mmo.map.panel.MapServiceUtil;
   
   public class RecentScenesPanel
   {
      
      private var _res:Sprite;
      
      private var _onCloseCallback:Function;
      
      public function RecentScenesPanel(param1:Sprite)
      {
         super();
         this._res = param1;
         this.init();
      }
      
      public function set onCloseCallback(param1:Function) : void
      {
         this._onCloseCallback = param1;
      }
      
      public function getVisible() : Boolean
      {
         return this._res.visible;
      }
      
      public function setVisible(param1:Boolean) : void
      {
         this._res.visible = param1;
      }
      
      private function init() : void
      {
         var _loc2_:Sprite = null;
         var _loc3_:TextField = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc1_:int = 0;
         while(_loc1_ < ConfigCompat.SHOW_RECENT_PLACES_NUM)
         {
            _loc2_ = this._res["info_" + _loc1_];
            _loc2_.visible = _loc1_ < ConfigCompat.historyScenes.length;
            _loc2_.mouseChildren = false;
            _loc3_ = _loc2_["info_sceneName"];
            if(_loc1_ < ConfigCompat.historyScenes.length)
            {
               _loc4_ = ConfigCompat.historyScenes[_loc1_];
               _loc5_ = ConfigReader.instance.getSceneDescription(_loc4_);
               _loc3_.text = _loc5_;
               _loc2_.buttonMode = true;
               _loc2_.mouseEnabled = true;
            }
            else
            {
               _loc3_.text = "";
               _loc2_.buttonMode = false;
               _loc2_.mouseEnabled = false;
            }
            _loc2_.addEventListener(MouseEvent.CLICK,this.onClickInfo);
            _loc2_.addEventListener(MouseEvent.MOUSE_OVER,this.onMouseOverFun);
            _loc2_.addEventListener(MouseEvent.MOUSE_OUT,this.onMouseOutFun);
            _loc1_++;
         }
         this._res["btnClose"].addEventListener(MouseEvent.CLICK,this.onClickClose);
      }
      
      private function onMouseOverFun(param1:MouseEvent) : void
      {
         DisplayUtil.applyAvatarGlow(DisplayObject(param1.target));
      }
      
      private function applyFilter(param1:DisplayObject, param2:Array) : void
      {
         var _loc3_:ColorMatrixFilter = new ColorMatrixFilter(param2);
         var _loc4_:Array = new Array();
         _loc4_.push(_loc3_);
         param1.filters = _loc4_;
      }
      
      private function onMouseOutFun(param1:MouseEvent) : void
      {
         DisplayUtil.clearFilters(DisplayObject(param1.target));
      }
      
      private function onClickInfo(param1:MouseEvent) : void
      {
         var _loc3_:String = null;
         var _loc2_:int = int(String(param1.target.name).split("_")[1]);
         _loc3_ = ConfigCompat.historyScenes[_loc2_];
         HttpCollectClientLogService.collectBigData(31);
         MapServiceUtil.jumpScene(_loc3_);
      }
      
      private function onClickClose(param1:MouseEvent) : void
      {
         if(this._onCloseCallback != null)
         {
            this._onCloseCallback.apply();
         }
      }
   }
}

