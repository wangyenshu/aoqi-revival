// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.loop
{
   import com.adobe.utils.StringUtil;
   import flash.events.Event;
   import mmo.common.DisplayUtil;
   import mmo.common.dialog.NewDialog;
   import mmo.common.event.EnterFrameManager;
   import mmo.common.unifiedicon.UnifiedIconLoader;
   
   public class LoopIconPlayer
   {
      
      private var _counter:int;
      
      private var _isDie:Boolean = false;
      
      private var _spCon:*;
      
      private var _arrayInfos:Array;
      
      private var _size:Number;
      
      private var _renderFun:Function;
      
      public function LoopIconPlayer(param1:Function = null)
      {
         super();
         this._renderFun = param1;
      }
      
      public function isDie() : Boolean
      {
         return this._isDie;
      }
      
      public function setIcon(param1:*, param2:Array, param3:Number = 60, param4:Number = 2) : *
      {
         this._isDie = false;
         this._spCon = param1;
         this._arrayInfos = param2;
         this._size = param3;
         if(this._renderFun == null && !this.checkInfo(this._arrayInfos))
         {
            return;
         }
         this._counter = 0;
         var _loc5_:int = Math.floor(25 * param4);
         _loc5_ = Math.max(1,_loc5_);
         EnterFrameManager.instance.registerFun(this.onEachFrame,null,_loc5_);
         this.refreshPetIcon();
         this._spCon.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemove);
         this._spCon.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemove);
      }
      
      private function checkInfo(param1:Array) : Boolean
      {
         var _loc3_:String = null;
         if(param1 == null || param1.length <= 0)
         {
            NewDialog.showSucceedMessage("arrayInfos为空!");
            return false;
         }
         var _loc2_:String = "";
         var _loc4_:int = 0;
         while(_loc4_ < param1.length)
         {
            _loc3_ = param1[_loc4_];
            if(_loc3_.indexOf(":") < 0)
            {
               if(_loc2_ != "")
               {
                  _loc2_ += ",";
               }
               _loc2_ += _loc3_;
            }
            _loc4_++;
         }
         if(_loc2_ == "")
         {
            return true;
         }
         NewDialog.showSucceedMessage("有不符合规定配置：" + _loc2_);
         return false;
      }
      
      private function onRemove(param1:Event) : void
      {
         this._spCon.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemove);
         this.dispose();
      }
      
      public function dispose() : void
      {
         this._isDie = true;
         EnterFrameManager.instance.removeFun(this.onEachFrame);
         if(this._spCon != null)
         {
            this._spCon.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemove);
         }
         this._spCon = null;
         this._arrayInfos = null;
      }
      
      private function onEachFrame() : void
      {
         ++this._counter;
         this._counter %= this._arrayInfos.length;
         this.refreshPetIcon();
      }
      
      private function refreshPetIcon() : void
      {
         if(this._spCon == null)
         {
            return;
         }
         var _loc1_:String = this._arrayInfos[this._counter];
         if(StringUtil.isNullOrEmpty(_loc1_))
         {
            return;
         }
         DisplayUtil.clearContainer(this._spCon);
         if(this._renderFun !== null)
         {
            this._renderFun(this._spCon,_loc1_);
         }
         else
         {
            UnifiedIconLoader.setIcon(this._spCon,_loc1_,this._size,true,false);
         }
      }
   }
}

