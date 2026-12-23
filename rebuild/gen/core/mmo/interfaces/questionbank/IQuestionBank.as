// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.questionbank
{
   import mmo.interfaces.IInitService;
   
   public interface IQuestionBank extends IInitService
   {
      
      function closePanel() : void;
      
      function showPanel(param1:int = 0) : void;
      
      function getNotReadMailCnt() : int;
   }
}

