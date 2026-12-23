// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.avatar.skininfo
{
   import mmo.interfaces.avatar.ActionInfo;
   import mmo.interfaces.avatar.SkinInfo;
   
   public class SkinInfoForStandMoviePet extends SkinInfo
   {
      
      public function SkinInfoForStandMoviePet()
      {
         super();
      }
      
      override public function get haveStandMovie() : Boolean
      {
         return true;
      }
      
      override protected function getActionInfo() : Array
      {
         return [ActionInfo.getStandMovieIntance("ddzn",0),ActionInfo.getStandMovieIntance("uuzn",1),ActionInfo.getStandMovieIntance("ldzn",0),ActionInfo.getStandMovieIntance("rdzn",0,1),ActionInfo.getStandMovieIntance("llzn",0),ActionInfo.getStandMovieIntance("rrzn",0,1),ActionInfo.getStandMovieIntance("luzn",1),ActionInfo.getStandMovieIntance("ruzn",1,1),ActionInfo.getInstance("ddwn",0,4,2),ActionInfo.getInstance("uuwn",1,4,2),ActionInfo.getInstance("ldwn",0,4,2),ActionInfo.getInstance("rdwn",0,4,2,1),ActionInfo.getInstance("llwn",0,4,2),ActionInfo.getInstance("rrwn",0,4,2,1),ActionInfo.getInstance("luwn",1,4,2),ActionInfo.getInstance("ruwn",1,4,2,1),ActionInfo.getInstance("lddn",0,1,0),ActionInfo.getInstance("rddn",0,1,0,1),ActionInfo.getInstance("ludn",1,1,0),ActionInfo.getInstance("rudn",1,1,0,1),ActionInfo.getInstance("ddsn",0,1,0),ActionInfo.getInstance("uusn",1,1,0),ActionInfo.getInstance("ldsn",0,1,0),ActionInfo.getInstance("rdsn",0,1,0,1),ActionInfo.getInstance("lusn",1,1,0),ActionInfo
         .getInstance("rusn",1,1,0,1),ActionInfo.getStandMovieIntance("ddzr",0),ActionInfo.getStandMovieIntance("uuzr",1),ActionInfo.getStandMovieIntance("ldzr",0),ActionInfo.getStandMovieIntance("rdzr",0,1),ActionInfo.getStandMovieIntance("llzr",0),ActionInfo.getStandMovieIntance("rrzr",0,1),ActionInfo.getStandMovieIntance("luzr",1),ActionInfo.getStandMovieIntance("ruzr",1,1),ActionInfo.getInstance("ddwr",0,4,2),ActionInfo.getInstance("uuwr",1,4,2),ActionInfo.getInstance("ldwr",0,4,2),ActionInfo.getInstance("rdwr",0,4,2,1),ActionInfo.getInstance("llwr",0,4,2),ActionInfo.getInstance("rrwr",0,4,2,1),ActionInfo.getInstance("luwr",1,4,2),ActionInfo.getInstance("ruwr",1,4,2,1),ActionInfo.getInstance("lddr",0,1,0),ActionInfo.getInstance("rddr",0,1,0,1),ActionInfo.getInstance("ludr",1,1,0),ActionInfo.getInstance("rudr",1,1,0,1),ActionInfo.getInstance("ddsr",0,1,0),ActionInfo.getInstance("uusr",1,1,0),ActionInfo.getInstance("ldsr",0,1,0),ActionInfo.getInstance("rdsr",0,1,0,1),ActionInfo.getInstance("lusr"
         ,1,1,0),ActionInfo.getInstance("rusr",1,1,0,1),ActionInfo.getStandMovieIntance("ddzf",0),ActionInfo.getStandMovieIntance("uuzf",1),ActionInfo.getStandMovieIntance("ldzf",0),ActionInfo.getStandMovieIntance("rdzf",0,1),ActionInfo.getStandMovieIntance("llzf",0),ActionInfo.getStandMovieIntance("rrzf",0,1),ActionInfo.getStandMovieIntance("luzf",1),ActionInfo.getStandMovieIntance("ruzf",1,1),ActionInfo.getInstance("ddwf",0,4,2),ActionInfo.getInstance("uuwf",1,4,2),ActionInfo.getInstance("ldwf",0,4,2),ActionInfo.getInstance("rdwf",0,4,2,1),ActionInfo.getInstance("llwf",0,4,2),ActionInfo.getInstance("rrwf",0,4,2,1),ActionInfo.getInstance("luwf",1,4,2),ActionInfo.getInstance("ruwf",1,4,2,1),ActionInfo.getInstance("lddf",0,1,0),ActionInfo.getInstance("rddf",0,1,0,1),ActionInfo.getInstance("ludf",1,1,0),ActionInfo.getInstance("rudf",1,1,0,1),ActionInfo.getInstance("ddsf",0,1,0),ActionInfo.getInstance("uusf",1,1,0),ActionInfo.getInstance("ldsf",0,1,0),ActionInfo.getInstance("rdsf",0,1,0,1),ActionInfo
         .getInstance("lusf",1,1,0),ActionInfo.getInstance("rusf",1,1,0,1)];
      }
   }
}

