// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component.tab
{
   public class AQConstructTabsParams
   {
      
      public var tabArray:Array = [];
      
      public var tabSeq:Array = null;
      
      public var defaultTabId:int = -1;
      
      public var tabButtonCls:String = null;
      
      public var panelOpeningParam:String = "showMainPanel";
      
      public var panelOpeningPrefixCreateFunc:Function = null;
      
      public var redPointKeyScramblingForClickOnce:String = "";
      
      public var innerTabAsyncCreateFunc:Function = null;
      
      private var _tabArrayCache:Array = null;
      
      public function AQConstructTabsParams()
      {
         super();
      }
      
      internal function getTabArray() : Array
      {
         var _loc1_:Array = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(this.tabSeq != null)
         {
            if(this._tabArrayCache == null)
            {
               this._tabArrayCache = [];
               _loc1_ = this.tabArray.concat();
               _loc2_ = 0;
               while(_loc2_ < this.tabSeq.length)
               {
                  _loc3_ = 0;
                  while(_loc3_ < _loc1_.length)
                  {
                     if(this.tabSeq[_loc2_] == _loc1_[_loc3_]["id"])
                     {
                        this._tabArrayCache.push(_loc1_[_loc3_]);
                        _loc1_.splice(_loc3_,1);
                        break;
                     }
                     _loc3_++;
                  }
                  _loc2_++;
               }
               _loc2_ = 0;
               while(_loc2_ < _loc1_.length)
               {
                  this._tabArrayCache.push(_loc1_[_loc2_]);
                  _loc2_++;
               }
            }
            return this._tabArrayCache;
         }
         return this.tabArray;
      }
   }
}

