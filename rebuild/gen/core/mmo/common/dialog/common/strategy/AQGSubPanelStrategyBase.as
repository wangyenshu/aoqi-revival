// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common.strategy
{
   import com.fairygui.GComponent;
   import mmo.common.DisplayUtil;
   import mmo.common.event.EnterFrameManager;
   import mmo.common.redpoint.RedPointEvent;
   import mmo.common.redpoint.RedPointManager;
   import mmo.loader.CompactDomain;
   import mmo.loader.common.datastructures.HashMap;
   
   public class AQGSubPanelStrategyBase extends DialogStrategy
   {
      
      protected var _tab:*;
      
      protected var _viewStack:GComponent;
      
      protected var _config:Array;
      
      protected var _otherParams:Object;
      
      protected var _parentDomain:CompactDomain;
      
      protected var _viewImpls:HashMap;
      
      protected var _containerMap:HashMap;
      
      protected var _configByKey:Object = {};
      
      protected var _configByConfigId:Object = {};
      
      protected var _insetRedPointIdMap:Object = {};
      
      protected var _needUpdateRedPointMap:Object = {};
      
      protected var _hadInit:Boolean = false;
      
      public function AQGSubPanelStrategyBase(param1:Array, param2:CompactDomain, param3:Object = null)
      {
         super();
         this._viewImpls = new HashMap();
         this._config = param1 || [];
         this._parentDomain = param2;
         this._otherParams = param3;
         this._containerMap = new HashMap();
      }
      
      protected function initConfigs(param1:Array, param2:Number = 0, param3:Number = 0) : void
      {
      }
      
      override public function init(param1:*) : void
      {
         super.init(param1);
         this.initConfigs(this._config);
         this._tab = (res as GComponent).getChild("__tab");
         this._viewStack = (res as GComponent).getChild("__viewStack").asCom;
         this.initTabOrTree();
         RedPointManager.instance.addEventListener(RedPointEvent.RPE_NodeUpdated,this.delayUpdateRedPoint);
         this.invalidateData();
      }
      
      public function invalidateData() : void
      {
         EnterFrameManager.instance.registerNextFrame(this.$invalidateData);
      }
      
      public function getSelectConfigIndex() : Number
      {
         return 0;
      }
      
      public function selectTabByConfigIndex(param1:Number) : Boolean
      {
         var _loc2_:* = this._configByConfigId[param1];
         if(Boolean(_loc2_))
         {
            return this.selectTabByConfig(_loc2_);
         }
         return false;
      }
      
      public function selectTabByKey(param1:Number) : Boolean
      {
         var _loc2_:* = this._configByKey[param1];
         if(Boolean(_loc2_))
         {
            return this.selectTabByConfigIndex(_loc2_["index"]);
         }
         return false;
      }
      
      protected function selectTabByConfig(param1:*) : Boolean
      {
         return false;
      }
      
      protected function updateRedPointByConfigIndex(param1:Number) : void
      {
         var _loc4_:* = undefined;
         var _loc5_:* = undefined;
         var _loc2_:* = this.getItemByConfigIndex(param1);
         var _loc3_:* = this._configByConfigId[param1];
         if(Boolean(_loc2_))
         {
            if(Boolean(_loc3_["redPointId"]) && RedPointManager.instance.getRedState(_loc3_["redPointId"]))
            {
               _loc4_ = isNaN(_loc3_["redPointOffsetX"]) && 0 || _loc3_["redPointOffsetX"];
               _loc5_ = isNaN(_loc3_["redPointOffsetY"]) && 0 || _loc3_["redPointOffsetY"];
               DisplayUtil.addRedDot(_loc2_,_loc2_.width - 16 + _loc4_,4 + _loc5_);
            }
            else
            {
               DisplayUtil.removeRedDot(_loc2_);
            }
         }
      }
      
      protected function getItemByConfigIndex(param1:Number) : GComponent
      {
         return null;
      }
      
      protected function updateRedPoint() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:* = undefined;
         for(_loc1_ in this._needUpdateRedPointMap)
         {
            _loc2_ = this._needUpdateRedPointMap[_loc1_];
            this.updateRedPointByConfigIndex(_loc2_);
         }
         this._needUpdateRedPointMap = {};
      }
      
      protected function delayUpdateRedPoint(param1:RedPointEvent) : void
      {
         var _loc2_:* = this._insetRedPointIdMap[param1.params["id"]];
         if(_loc2_ != null)
         {
            this._needUpdateRedPointMap[_loc2_] = _loc2_;
            this.updateRedPoint();
         }
      }
      
      protected function $invalidateData() : void
      {
      }
      
      protected function initTabOrTree() : void
      {
      }
      
      override public function dispose() : void
      {
         RedPointManager.instance.removeEventListener(RedPointEvent.RPE_NodeUpdated,this.delayUpdateRedPoint);
         EnterFrameManager.instance.removeFun(this.updateRedPoint);
         EnterFrameManager.instance.removeFun(this.$invalidateData);
         this._otherParams = null;
         this._parentDomain = null;
         this._containerMap.eachValue(function(param1:*):void
         {
            param1.removeFromParent();
            param1.dispose();
         });
         this._viewImpls.clear();
         this._viewImpls = null;
         this._containerMap.clear();
         this._containerMap = null;
         this._tab = null;
         this._viewStack = null;
         this._config = null;
         super.dispose();
      }
   }
}

