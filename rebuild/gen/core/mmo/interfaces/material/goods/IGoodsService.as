// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.goods
{
   import mmo.interfaces.IService;
   
   public interface IGoodsService extends IService
   {
      
      function getGoodsMap() : Object;
      
      function getGoods(param1:int, param2:int) : Goods;
      
      function checkBuyGoods(param1:int, param2:int, param3:int) : Boolean;
   }
}

