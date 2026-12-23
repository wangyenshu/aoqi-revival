// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.component.page
{
   public class PageDatas
   {
      
      private var data:Array;
      
      private var numPerPage:int;
      
      private var totalPage:int;
      
      public function PageDatas(param1:Array, param2:int)
      {
         super();
         this.numPerPage = param2;
         this.updateData(param1);
      }
      
      public function get getTotalPage() : int
      {
         this.totalPage = (this.data.length - 1) / this.numPerPage + 1;
         if(this.totalPage == 0)
         {
            this.totalPage = 1;
         }
         return this.totalPage;
      }
      
      public function updateData(param1:Array, param2:int = -1) : void
      {
         this.data = param1;
         if(param2 != -1)
         {
            this.numPerPage = param2;
         }
         this.totalPage = (param1.length - 1) / this.numPerPage + 1;
         if(this.totalPage == 0)
         {
            this.totalPage = 1;
         }
      }
      
      public function getPageData(param1:int) : Array
      {
         var _loc4_:int = 0;
         if(param1 <= 0)
         {
            throw new Error("page <= 0");
         }
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         while(_loc3_ < this.numPerPage)
         {
            _loc4_ = _loc3_ + this.numPerPage * (param1 - 1);
            if(_loc4_ >= this.data.length)
            {
               break;
            }
            _loc2_.push(this.data[_loc4_]);
            _loc3_++;
         }
         return _loc2_;
      }
   }
}

