package mmo.iconservice2014
{
   import com.adobe.utils.ArrayUtil;
   import com.adobe.utils.StringUtil;
   import flash.display.DisplayObject;
   import flash.display.InteractiveObject;
   import flash.events.EventDispatcher;
   import flash.utils.Dictionary;
   import mmo.revival.Trace;
   import mmo.common.DisplayUtil;
   import mmo.common.event.EnterFrameManager;
   import mmo.common.utils.dt.GodMode;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.icon.IIconService;
   import mmo.interfaces.icon.IconInfo;
   import mmo.loader.layer.LayerManager;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   
   public class IconServiceBase extends EventDispatcher implements IIconService
   {
      
      protected var _map:Dictionary = null;
      
      private var _sceneInited:Boolean = false;
      
      private var _isRemoveAll:Boolean = false;
      
      public function IconServiceBase()
      {
         super();
         this.init();
      }
      
      /** REVIVAL: icons kept off the bars (the player's choice): the activities' icons of the HUD
       *  (空皇超进化 yingxiongkonghuang, 大地主宰 dadizhuzai, 魔尊降临 mozuncome, 月夜狂欢
       *  monthcarnival), 每日好礼 (zaixianshouhu, the online gift), 烈焰Y (simplepanelhud,
       *  奥奇广场's), 满级龙凤 (longfenglottery), 月签到 (monthlysignin), 活跃之星 (activestar),
       *  年费倒数·次元圣使 (ciyuanshengshi: the year VIP of 2015, which a later copy of the login
       *  script interactext/loginaddicon put at the top left for a VIP) and 钻石任务 (by its tip).
       *  They are kept (getIconByKey still answers, for the code that adds them), not shown. */
      public static const HIDDEN_KEYS:Array = ["yingxiongkonghuang", "dadizhuzai", "mozuncome", "monthcarnival", "zaixianshouhu", "simplepanelhud", "longfenglottery", "monthlysignin", "activestar", "ciyuanshengshi"];

      public static const HIDDEN_TIPS:Array = ["钻石任务"];

      private var _hidden:Dictionary = new Dictionary();

      public function insert(param1:String, param2:InteractiveObject, param3:int, param4:String, param5:int = 0, param6:int = -1) : void
      {
         if(GodMode.isThat(GodMode.STATE_MASK_HUD))
         {
            return;
         }
         if(param1 in this._map)
         {
            throw new Error(this + "key[" + param1 + "] 已经存在!");
         }
         Trace.log("hud icon: " + param1 + " (" + param4 + ")" + ((HIDDEN_KEYS.indexOf(param1) >= 0 || HIDDEN_TIPS.indexOf(param4) >= 0) ? ", kept off" : ""));
         if(HIDDEN_KEYS.indexOf(param1) >= 0 || HIDDEN_TIPS.indexOf(param4) >= 0)
         {
            this._hidden[param1] = new IconInfo(param1,param2,param3,param4,param5,param6);
            return;
         }
         var _loc7_:IconInfo = new IconInfo(param1,param2,param3,param4,param5,param6);
         this._map[param1] = _loc7_;
         this.update();
      }
      
      public function getIconByKey(param1:String) : InteractiveObject
      {
         var _loc2_:IconInfo = null;
         if(param1 in this._map)
         {
            _loc2_ = this._map[param1];
            return _loc2_.icon;
         }
         if(param1 in this._hidden)
         {
            return IconInfo(this._hidden[param1]).icon;
         }
         return null;
      }
      
      public function remove(param1:String) : Boolean
      {
         if(param1 in this._hidden)
         {
            delete this._hidden[param1];
            return true;
         }
         var _loc2_:DisplayObject = null;
         if(param1 in this._map)
         {
            _loc2_ = IconInfo(this._map[param1]).icon as DisplayObject;
            DisplayUtil.stopAndRemove(_loc2_);
            delete this._map[param1];
            this.update();
            return true;
         }
         return false;
      }
      
      public function resetTips(param1:String, param2:String) : void
      {
         var _loc3_:IconInfo = this._map[param1];
         if(_loc3_ == null)
         {
            return;
         }
         _loc3_.tips = param2;
         this.addTips(_loc3_.icon,param2,0,0);
      }
      
      public function refreash() : void
      {
         this._isRemoveAll = false;
         this.update();
      }
      
      public function update() : void
      {
         if(!this._sceneInited)
         {
            return;
         }
         if(this._isRemoveAll)
         {
            return;
         }
         var _loc1_:Array = this.getSortedArrays();
         this.addAllIcon(_loc1_);
      }
      
      public function clearAllIcon() : void
      {
         var _loc1_:String = null;
         var _loc2_:DisplayObject = null;
         this._isRemoveAll = true;
         for(_loc1_ in this._map)
         {
            _loc2_ = IconInfo(this._map[_loc1_]).icon as DisplayObject;
            if(LayerManager.getBaseControl().contains(_loc2_))
            {
               LayerManager.getBaseControl().removeChild(_loc2_);
            }
         }
      }
      
      protected function addAllIcon(param1:Array) : void
      {
         throw new Error("addAllIcon方法未由子类重写");
      }
      
      protected function getSortedArrays() : Array
      {
         var _loc2_:IconInfo = null;
         var _loc3_:Array = null;
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc6_:Array = null;
         var _loc1_:Object = {};
         for each(_loc2_ in this._map)
         {
            _loc5_ = null;
            if(_loc1_.hasOwnProperty(String(_loc2_.row)))
            {
               _loc5_ = _loc1_[_loc2_.row] as Array;
            }
            else
            {
               _loc5_ = [];
               _loc1_[_loc2_.row] = _loc5_;
            }
            _loc5_.push(_loc2_);
         }
         _loc3_ = [];
         for(_loc4_ in _loc1_)
         {
            _loc6_ = this.getSortedArray(_loc1_[_loc4_]);
            _loc3_.push(_loc6_);
         }
         return _loc3_;
      }
      
      protected function getSortedArray(param1:Array) : Array
      {
         var _loc2_:Array = ArrayUtil.copyArray(param1);
         _loc2_.sortOn("priority",Array.NUMERIC | Array.DESCENDING);
         return _loc2_;
      }
      
      protected function addTips(param1:InteractiveObject, param2:String, param3:Number, param4:Number) : void
      {
         if(StringUtil.isNullOrEmpty(param2))
         {
            return;
         }
         TipsManager.getInstance().removeTips(param1);
         TipsManager.getInstance().addTips(param1,param2);
      }
      
      private function init() : void
      {
         this._map = new Dictionary();
         if(SceneManager.getInstance().loadedSceneInfo != null)
         {
            this.onNextFrame();
         }
         else
         {
            SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_INITED,this.onSceneInited);
         }
      }
      
      private function onSceneInited(param1:SceneManagerEvent) : void
      {
         SceneManager.getInstance().removeEventListener(SceneManagerEvent.SCENE_INITED,this.onSceneInited);
         EnterFrameManager.instance.registerNextFrame(this.onNextFrame);
      }
      
      private function onNextFrame() : void
      {
         this._sceneInited = true;
         this.update();
      }
   }
}

