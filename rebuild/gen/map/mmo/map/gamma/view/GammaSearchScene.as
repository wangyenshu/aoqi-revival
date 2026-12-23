// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.gamma.view
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.helper.ActUtil;
   import mmo.map.search.SceneMatchData;
   import mmo.map.search.SearchPanelBase;
   
   public class GammaSearchScene extends SearchPanelBase
   {
      
      private var _callBack:Function;
      
      private var _res:Sprite;
      
      private var _resHelper:SetResPacker;
      
      private var _arrayShowData:Array;
      
      private const TotalItem:int = 8;
      
      public function GammaSearchScene(param1:Function, param2:Sprite)
      {
         super(param2,this.TotalItem,100);
         this._callBack = param1;
         this._res = param2;
         this._resHelper = new SetResPacker(param2);
         param2.addEventListener(MouseEvent.CLICK,this.onClickView);
         this.hideView();
      }
      
      override public function dispose() : void
      {
         super.dispose();
         this._res.removeEventListener(MouseEvent.CLICK,this.onClickView);
         this._resHelper = null;
      }
      
      public function showView() : void
      {
         show();
      }
      
      private function hideView() : void
      {
         hide();
      }
      
      override protected function getData(param1:Function) : void
      {
         var _loc2_:* = SceneMatchData.instance.getSceneMaps();
         this.onRresh(_loc2_,param1);
      }
      
      private function onRresh(param1:Array, param2:Function) : void
      {
         var _loc8_:Object = null;
         var _loc3_:Array = [];
         this._arrayShowData = [];
         totalPageNum = int(Math.ceil(param1.length / perPageNum));
         totalPageNum = totalPageNum <= 0 ? 1 : totalPageNum;
         pagedataComponent.pagingDataPageComponent.updateTotalPage(totalPageNum);
         var _loc4_:int = int(pagedataComponent.pagingDataPageComponent.getCurrentPage);
         var _loc5_:int = (_loc4_ - 1) * perPageNum;
         var _loc6_:int = _loc4_ * perPageNum;
         var _loc7_:Array = param1.slice(_loc5_,_loc6_);
         for each(_loc8_ in _loc7_)
         {
            if(!(_loc8_.hasOwnProperty("offline") && _loc8_.offline))
            {
               _loc3_.push({
                  "info_sceneName":_loc8_.desc,
                  "info_name":_loc8_.name
               });
               this._arrayShowData.push({
                  "desc":_loc8_.desc,
                  "name":_loc8_.name
               });
            }
         }
         param2.apply(null,[_loc3_]);
      }
      
      private function onClickView(param1:MouseEvent) : void
      {
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc2_:String = DisplayObject(param1.target).name;
         if(_loc2_ == "btnHideScene")
         {
            this.hideView();
            return;
         }
         if(_loc2_ == "btnSelect")
         {
            _loc3_ = DisplayObject(param1.target).parent.name;
            _loc4_ = int(_loc3_.substr("info".length));
            this.setSelectItem(_loc4_);
            return;
         }
      }
      
      override protected function onReset() : void
      {
         var _loc1_:Array = null;
         super.onReset();
         _loc1_ = SceneMatchData.instance.getSceneMaps();
         this.resetData(_loc1_);
      }
      
      override protected function search(param1:*) : void
      {
         var _loc2_:Array = null;
         if(pagedataComponent == null || pagedataComponent.pagingDataPageComponent == null)
         {
            return;
         }
         if(param1 == "")
         {
            _loc2_ = SceneMatchData.instance.getSceneMaps();
            this.resetData(_loc2_);
            mcSearch.gotoAndStop(1);
         }
         else
         {
            _loc2_ = SceneMatchData.instance.getSceneNamesByWords(param1);
            this.resetData(_loc2_);
            mcSearch.gotoAndStop(2);
         }
      }
      
      private function resetData(param1:Array) : void
      {
         var allscenes:Array = param1;
         pagedataComponent.isOverlapCacheDatas = true;
         pagedataComponent.pagingDataPageComponent.setCurrentPage(1);
         pagedataComponent.addGetPageDataByServerFunc(function(param1:Function):void
         {
            onRresh(allscenes,param1);
         });
         pagedataComponent.updateCurPageCommponents();
      }
      
      private function setSelectItem(param1:int) : void
      {
         var _loc2_:Object = this._arrayShowData[param1];
         if(_loc2_ == null)
         {
            return;
         }
         this.hideView();
         ActUtil.applyCallback(this._callBack,[_loc2_]);
      }
   }
}

