// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the decompiled constant is set in the constructor, which the compiler refuses: a variable.
package mmo.npcservice.barrage.module
{
   import mmo.common.dialog.NewDialog;
   
   public class TaskBarrageTextFilter
   {
      
      private var filterFunc:Array;
      
      private var filter:TextFilter;
      
      public function TaskBarrageTextFilter()
      {
         this.filterFunc = [this.checkRepeatText,this.checkHadChinese];
         super();
         this.filter = new TextFilter();
      }
      
      public function checkText(param1:String) : Boolean
      {
         var _loc2_:Function = null;
         for each(_loc2_ in this.filterFunc)
         {
            if(!_loc2_(param1))
            {
               return false;
            }
         }
         return true;
      }
      
      private function checkRepeatText(param1:String) : Boolean
      {
         var _loc2_:Boolean = this.filter.checkRepeatText(param1);
         if(!_loc2_)
         {
            NewDialog.showFailMessage("请不要输入太多重复的词语哦！");
         }
         return _loc2_;
      }
      
      private function checkHadChinese(param1:String) : Boolean
      {
         var _loc2_:Boolean = this.filter.checkHadChinese(param1);
         if(!_loc2_)
         {
            NewDialog.showFailMessage("请输入汉字对故事进行评论或吐槽哦！");
         }
         return _loc2_;
      }
   }
}

class TextFilter
{
   
   private static const ChinesePattern:RegExp = /[一-龥]+/gi;
   
   private static const MaxRepeatStrNum:int = 4;
   
   public function TextFilter()
   {
      super();
   }
   
   public function checkRepeatText(param1:String) : Boolean
   {
      var _loc3_:String = null;
      var _loc4_:String = null;
      if(param1.length < MaxRepeatStrNum * 2)
      {
         return true;
      }
      var _loc2_:int = 0;
      while(_loc2_ <= param1.length - MaxRepeatStrNum * 2)
      {
         _loc3_ = param1.substr(_loc2_,MaxRepeatStrNum);
         _loc4_ = param1.substr(_loc2_ + MaxRepeatStrNum);
         if(_loc4_.indexOf(_loc3_) != -1)
         {
            return false;
         }
         _loc2_++;
      }
      return true;
   }
   
   public function checkHadChinese(param1:String) : Boolean
   {
      var _loc2_:String = param1.replace(ChinesePattern,"");
      return _loc2_.length != param1.length;
   }
}
