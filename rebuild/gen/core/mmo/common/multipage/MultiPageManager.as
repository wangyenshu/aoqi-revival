// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.multipage
{
   public class MultiPageManager
   {
      
      private var _container:*;
      
      private var _domain:*;
      
      private var _curPage:IPage;
      
      private var _pages:Object = {};
      
      private var _contructMap:Object = {};
      
      public function MultiPageManager(param1:*, param2:* = null)
      {
         super();
         this._container = param1;
         this._domain = param2;
      }
      
      public function dispose() : void
      {
         var _loc1_:IPage = null;
         for each(_loc1_ in this._pages)
         {
            _loc1_ == null || _loc1_.dispose();
         }
         this._pages = null;
         this._contructMap = null;
         this._domain = null;
      }
      
      public function addPage(param1:*, param2:Class, param3:* = null) : void
      {
         this._contructMap[param1] = {
            "constructor":param2,
            "params":param3
         };
      }
      
      public function showPage(param1:*) : Boolean
      {
         this._curPage == null || (this._curPage.visible = false);
         this._curPage = this.getPage(param1);
         if(this._curPage == null)
         {
            return false;
         }
         this._curPage.visible = true;
         return true;
      }
      
      public function get allPage() : Object
      {
         return this._pages;
      }
      
      public function get curPage() : IPage
      {
         return this._curPage;
      }
      
      private function getPage(param1:*) : IPage
      {
         if(!this._pages.hasOwnProperty(param1))
         {
            this._pages[param1] = this.createPage(param1);
         }
         return IPage(this._pages[param1]);
      }
      
      private function createPage(param1:*) : IPage
      {
         if(!this._contructMap.hasOwnProperty(param1))
         {
            return null;
         }
         var _loc2_:Class = this._contructMap[param1]["constructor"];
         var _loc3_:IPage = new _loc2_();
         _loc3_.createView(param1,this._container,this._contructMap[param1]["params"],this._domain);
         return _loc3_;
      }
      
      private function compile() : void
      {
      }
   }
}

