// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common.strategy
{
   import flash.utils.getQualifiedClassName;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.utils.dt.redisrank.render.IRankCellRenderer;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.play.dialog.InteractUtil;
   import mmo.util.component.page.PageComponentEvent;
   import mmo.util.component.page.PagingDataPageComponent;
   
   public class PageComponentStrategy extends DialogStrategy
   {
      
      private static const PAGE_DATA_ARRAY_KEY:String = "rl";
      
      private static const RANK_SIZE_KEY:String = "rs";
      
      private static const REDIS_RANK_TYPE_KEY:String = "rt";
      
      private static const REDIS_EXT_KEY:String = "ext";
      
      private static const MY_RANK_KEY:String = "my";
      
      private static const FILL_RANK_KEY:String = "rank";
      
      private var NUM_PER_PAGE:int;
      
      private var _pageComponent:PagingDataPageComponent;
      
      private var _dataArr:Array = [];
      
      private var _changedUpdateFun:Function;
      
      private var _getServerDataArrFun:Function;
      
      private var _totalPage:int = -1;
      
      private var _cellRendererCls:Class;
      
      private var _cellRenderers:Vector.<IRankCellRenderer>;
      
      private var _setResPacker:ISetResPacker;
      
      private var _clickHelper:ClickHelper;
      
      private var _myRank:int = -1;
      
      private var _initFirstPageRankServerParams:Object;
      
      private var _firstPageRankServerParamsMap:Object;
      
      private var _cacheFullSourceDataArrMap:Object;
      
      private var _isFirstServerParams:Boolean;
      
      private var _forceUpdateRankData:Boolean = false;
      
      private var _firstPage:int = 1;
      
      public function PageComponentStrategy(param1:*, param2:Function = null, param3:int = 10, param4:Function = null, param5:int = -1)
      {
         super();
         if(this.checkIsServerRspnParams(param1))
         {
            if(!this.checkMustBeFirstPage(param1))
            {
               throw new Error("dataArrOrServerParams 必须是redis 排行第一页数据，需包含rs,my字段(我的排名以及排行榜长度，仅第一页才会给)!");
            }
            this._dataArr = param1[PAGE_DATA_ARRAY_KEY];
            if(this.checkHasProperty(param1,MY_RANK_KEY))
            {
               this._myRank = param1[MY_RANK_KEY];
            }
            this._isFirstServerParams = true;
            this._firstPageRankServerParamsMap = {};
            this._initFirstPageRankServerParams = param1;
         }
         else
         {
            this._cacheFullSourceDataArrMap = {};
            param1 = param1 == null ? [] : param1;
            this._dataArr = param1.concat();
            this._cacheFullSourceDataArrMap[PagingDataPageComponent.DEFAULT_PAGE_DATA_TYPE] = this._dataArr;
         }
         this._changedUpdateFun = param2;
         this.NUM_PER_PAGE = param3;
         this._getServerDataArrFun = param4;
         this.initAboutTotalPage(param1,param5);
      }
      
      private function initAboutTotalPage(param1:*, param2:int) : void
      {
         var _loc3_:int = 0;
         if(param2 == -1)
         {
            if(this.checkIsServerRspnParams(param1))
            {
               if(this.checkHasProperty(param1,RANK_SIZE_KEY))
               {
                  _loc3_ = int(param1[RANK_SIZE_KEY]);
                  this._totalPage = this.getPageByRank(_loc3_);
               }
               else
               {
                  this._totalPage = this.getPageByRank(this._dataArr.length);
               }
            }
            else
            {
               this._totalPage = this.getPageByRank(this._dataArr.length);
            }
         }
         else
         {
            this._totalPage = param2;
         }
      }
      
      public function setCellRenderer(param1:Class) : void
      {
         this._cellRendererCls = param1;
         this._cellRenderers = new Vector.<IRankCellRenderer>();
      }
      
      public function setForceUpdateRankData(param1:Boolean) : void
      {
         this._forceUpdateRankData = param1;
      }
      
      public function updateData(param1:*, param2:int = -1, param3:* = false, param4:String = "default") : void
      {
         var _loc5_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc6_:Boolean = false;
         if(this.checkIsServerRspnParams(param1))
         {
            if(!this.checkMustBeFirstPage(param1))
            {
               throw new Error("dataArrOrServerParams 必须是redis 排行第一页数据，需包含rs,my字段(我的排名以及排行榜长度，仅第一页才会给)!");
            }
            this._dataArr = param1[PAGE_DATA_ARRAY_KEY];
            if(this.checkHasProperty(param1,MY_RANK_KEY))
            {
               this._myRank = param1[MY_RANK_KEY];
            }
            if(this.checkHasProperty(param1,RANK_SIZE_KEY))
            {
               _loc7_ = int(param1[RANK_SIZE_KEY]);
               _loc5_ = this.getPageByRank(_loc7_);
            }
            else
            {
               _loc5_ = this.getPageByRank(this._dataArr.length);
            }
            if(param4 == PagingDataPageComponent.DEFAULT_PAGE_DATA_TYPE && this.checkHasProperty(param1,REDIS_RANK_TYPE_KEY))
            {
               param4 = param1[REDIS_RANK_TYPE_KEY];
               if(this.checkHasProperty(param1,REDIS_EXT_KEY))
               {
                  param4 += "_" + param1[REDIS_EXT_KEY];
               }
               _loc6_ = true;
            }
            this._isFirstServerParams = true;
         }
         else
         {
            this._dataArr = param1.concat();
            _loc5_ = this.getPageByRank(this._dataArr.length);
            if(this._cacheFullSourceDataArrMap == null)
            {
               this._cacheFullSourceDataArrMap = {};
            }
            this._cacheFullSourceDataArrMap[param4] = this._dataArr;
         }
         if(Boolean(this._pageComponent))
         {
            if(this._pageComponent.getCurDataType() != param4)
            {
               _loc6_ = true;
            }
            this._pageComponent.changePageDataType(param4);
         }
         if(Boolean(param3) || _loc6_)
         {
            this.updateTotalPage(_loc5_);
         }
         if(Boolean(this._pageComponent))
         {
            this._pageComponent.setCurrentPage(param2 != -1 ? param2 : int(this._pageComponent.getCurrentPage));
         }
         if(Boolean(this._pageComponent))
         {
            _loc8_ = int(this._pageComponent.getCurrentPage);
            if(_loc8_ > this._pageComponent.getTotalPage)
            {
               this._pageComponent.setCurrentPage(1);
            }
         }
         if(this.checkIsServerRspnParams(param1))
         {
            this.cacheAndRenderCallback(param1);
         }
         else
         {
            this.renderExtraFullSourceArr();
         }
      }
      
      public function changeCacheDataType(param1:String) : void
      {
         this._pageComponent.changePageDataType(param1);
         if(this._cacheFullSourceDataArrMap != null && this._cacheFullSourceDataArrMap[param1] != null)
         {
            this._dataArr = this._cacheFullSourceDataArrMap[param1];
         }
         else
         {
            this._dataArr = [];
         }
         this._pageComponent.setCurrentPage(1);
         if(Boolean(this._firstPageRankServerParamsMap) && this._firstPageRankServerParamsMap[param1] != null)
         {
            this.cacheAndRenderCallback(this._firstPageRankServerParamsMap[param1]);
         }
         else
         {
            this.renderExtraFullSourceArr();
         }
      }
      
      private function updateTotalPage(param1:int) : void
      {
         if(Boolean(this._pageComponent))
         {
            this._pageComponent.updateTotalPage(param1);
         }
      }
      
      public function setCurrentPage(param1:int) : void
      {
         this._pageComponent.setCurrentPage(param1);
      }
      
      public function updateCurrentPage() : void
      {
         this._pageComponent.setCurrentPage(this._pageComponent.getCurrentPage);
      }
      
      public function getCurrentPageData() : Array
      {
         return this.getShowDataArray().concat();
      }
      
      public function get currentPage() : int
      {
         return this._pageComponent.getCurrentPage;
      }
      
      public function get totalPage() : int
      {
         return this._pageComponent.getTotalPage;
      }
      
      public function set firstPage(param1:int) : *
      {
         this._firstPage = param1;
      }
      
      public function get pageComponent() : PagingDataPageComponent
      {
         return this._pageComponent;
      }
      
      override public function init(param1:*) : void
      {
         super.init(param1);
         this._setResPacker = setRes;
         this._clickHelper = new ClickHelper(res);
         this.addListeners();
         this.initCellRenderers();
         this.initPageComponent();
         this.renderWhenInit();
      }
      
      private function renderWhenInit() : void
      {
         if(this._initFirstPageRankServerParams != null)
         {
            this.cacheAndRenderCallback(this._initFirstPageRankServerParams);
         }
         else
         {
            this.renderExtraFullSourceArr();
         }
      }
      
      private function addListeners() : void
      {
         this._clickHelper.regClickFunc("btnMyRank",this.onMyRank);
      }
      
      public function onMyRank() : void
      {
         if(this._myRank > 0)
         {
            this._pageComponent.setCurrentPage(this.getPageByRank(this._myRank));
         }
      }
      
      public function getMyRank() : int
      {
         return this._myRank;
      }
      
      private function initCellRenderers() : void
      {
         var _loc1_:int = 0;
         if(this._cellRendererCls != null && this._cellRenderers.length == 0)
         {
            _loc1_ = 0;
            while(_loc1_ < this.NUM_PER_PAGE)
            {
               this._cellRenderers[_loc1_] = new this._cellRendererCls(this._setResPacker.getChild("spCell_" + _loc1_));
               _loc1_++;
            }
         }
      }
      
      public function getAllCell() : Vector.<IRankCellRenderer>
      {
         return this._cellRenderers;
      }
      
      private function initPageComponent() : void
      {
         this._pageComponent = new PagingDataPageComponent(this._setResPacker.getChild("btnL"),this._setResPacker.getChild("btnR"),this._setResPacker.getChild("txtPage"),this._setResPacker.getChild("btnFirst"),this._setResPacker.getChild("btnLast"),this._totalPage);
         this._pageComponent.addEventListener(PageComponentEvent.ON_PAGE_CHANGE,this.onPageChange);
         this._pageComponent.setCurrentPage(this._firstPage);
         this.autoSetCacheKeyIfExsitRt();
      }
      
      private function autoSetCacheKeyIfExsitRt() : void
      {
         var _loc1_:String = null;
         if(this._initFirstPageRankServerParams != null)
         {
            if(this._pageComponent.getCurDataType() == PagingDataPageComponent.DEFAULT_PAGE_DATA_TYPE && this.checkHasProperty(this._initFirstPageRankServerParams,REDIS_RANK_TYPE_KEY))
            {
               _loc1_ = this._initFirstPageRankServerParams[REDIS_RANK_TYPE_KEY];
               if(this.checkHasProperty(this._initFirstPageRankServerParams,REDIS_EXT_KEY))
               {
                  _loc1_ += "_" + this._initFirstPageRankServerParams[REDIS_EXT_KEY];
               }
               this._pageComponent.changePageDataType(_loc1_);
               this._pageComponent.updateTotalPage(this._totalPage);
            }
         }
      }
      
      private function getPageByRank(param1:int) : int
      {
         if(param1 <= 0)
         {
            param1 = 1;
         }
         return int((param1 - 1) / this.NUM_PER_PAGE) + 1;
      }
      
      public function get startIdx() : int
      {
         return (this._pageComponent.getCurrentPage - 1) * this.NUM_PER_PAGE;
      }
      
      private function getShowDataArray() : Array
      {
         var _loc2_:Array = null;
         var _loc1_:Array = this._pageComponent.getCurrentPageData();
         if(_loc1_ != null)
         {
            _loc1_ = _loc1_.concat().splice(0,this.NUM_PER_PAGE);
         }
         else
         {
            _loc2_ = this._dataArr.concat();
            _loc1_ = _loc2_.splice(this.startIdx,this.NUM_PER_PAGE);
         }
         return _loc1_;
      }
      
      private function onPageChange(param1:PageComponentEvent) : void
      {
         var _loc2_:Array = this.getShowDataArray();
         if(_loc2_ == null || _loc2_.length == 0 || this._forceUpdateRankData)
         {
            _loc2_ = [];
            if(this._getServerDataArrFun != null)
            {
               if(!this._isFirstServerParams)
               {
                  if(this._getServerDataArrFun.length == 2)
                  {
                     InteractUtil.applyCallback(this._getServerDataArrFun,[this.startIdx,this.NUM_PER_PAGE]);
                  }
                  else
                  {
                     InteractUtil.applyCallback(this._getServerDataArrFun,[this.startIdx,this.NUM_PER_PAGE,this.cacheAndRenderCallback]);
                  }
               }
            }
         }
         this._isFirstServerParams = false;
         this.renderCells(_loc2_);
         InteractUtil.applyCallback(this._changedUpdateFun,[_loc2_]);
      }
      
      private function renderCells(param1:Array) : void
      {
         var _loc2_:int = 0;
         if(this._cellRenderers != null && this._cellRenderers.length > 0)
         {
            _loc2_ = 0;
            while(_loc2_ < this.NUM_PER_PAGE)
            {
               if(_loc2_ < param1.length)
               {
                  this.tryFillRankProperty(param1[_loc2_],_loc2_);
                  this._cellRenderers[_loc2_].setData(param1[_loc2_]);
               }
               else
               {
                  this._cellRenderers[_loc2_].setData(null);
               }
               _loc2_++;
            }
         }
      }
      
      private function tryFillRankProperty(param1:Object, param2:int) : void
      {
         if(param1 != null && getQualifiedClassName(param1) === "Object" && typeof param1 === "object" && !param1.hasOwnProperty(FILL_RANK_KEY))
         {
            param1[FILL_RANK_KEY] = this.startIdx + 1 + param2;
         }
      }
      
      private function cacheAndRenderCallback(param1:*) : void
      {
         var _loc2_:Array = null;
         if(param1 is Array)
         {
            _loc2_ = param1;
         }
         else if(this.checkIsServerRspnParams(param1))
         {
            _loc2_ = param1[PAGE_DATA_ARRAY_KEY];
            this.renderExtraData(param1);
         }
         else
         {
            _loc2_ = param1;
         }
         this._pageComponent.cacheCurrentPageData(_loc2_);
         this.renderCells(_loc2_);
      }
      
      private function renderExtraData(param1:Object) : void
      {
         var _loc2_:int = 0;
         if(this.checkHasProperty(param1,MY_RANK_KEY))
         {
            this._myRank = param1[MY_RANK_KEY];
            this._setResPacker.setText("txtMyRank",this._myRank <= 0 ? "暂无排名" : this._myRank);
            this._setResPacker.setFrame("mcMyRank",this._myRank <= 0 ? 1 : 2);
            if(this._setResPacker.getChild("mcMyRank") != null)
            {
               this._setResPacker.setText("mcMyRank.txtMyRank",this._myRank);
            }
            this._setResPacker.setVisible("btnMyRank",this._myRank > 0);
            if(this._firstPageRankServerParamsMap == null)
            {
               this._firstPageRankServerParamsMap = {};
            }
            this._firstPageRankServerParamsMap[this._pageComponent.getCurDataType()] = param1;
         }
         if(this.checkHasProperty(param1,RANK_SIZE_KEY))
         {
            _loc2_ = int(param1[RANK_SIZE_KEY]);
            this._setResPacker.setVisible("spNoData",_loc2_ <= 0);
            this.updateTotalPage(this.getPageByRank(_loc2_));
         }
      }
      
      private function renderExtraFullSourceArr() : void
      {
         var _loc1_:int = int(this._dataArr.length);
         this._setResPacker.setVisible("spNoData",_loc1_ <= 0);
      }
      
      private function checkIsServerRspnParams(param1:*) : Boolean
      {
         if(param1 is Array)
         {
            return false;
         }
         if(this.checkHasProperty(param1,PAGE_DATA_ARRAY_KEY))
         {
            return true;
         }
         return false;
      }
      
      private function checkMustBeFirstPage(param1:*) : Boolean
      {
         if(this.checkHasProperty(param1,RANK_SIZE_KEY))
         {
            return true;
         }
         return false;
      }
      
      private function checkHasProperty(param1:Object, param2:String) : Boolean
      {
         if(param1 != null && param1.hasOwnProperty(param2))
         {
            return true;
         }
         return false;
      }
      
      private function disposePageComponent() : void
      {
         if(Boolean(this._pageComponent))
         {
            this._pageComponent.disposeComponent();
            this._pageComponent.removeEventListener(PageComponentEvent.ON_PAGE_CHANGE,this.onPageChange);
            this._pageComponent = null;
         }
      }
      
      override public function dispose() : void
      {
         if(Boolean(this._cellRenderers))
         {
            this._cellRenderers.forEach(function(param1:IRankCellRenderer, param2:int, param3:*):*
            {
               param1.dispose();
            });
         }
         this._initFirstPageRankServerParams = null;
         this._firstPageRankServerParamsMap = null;
         this._cacheFullSourceDataArrMap = null;
         this.disposePageComponent();
         if(Boolean(this._clickHelper))
         {
            this._clickHelper.dispose();
            this._clickHelper = null;
         }
         super.dispose();
      }
   }
}

