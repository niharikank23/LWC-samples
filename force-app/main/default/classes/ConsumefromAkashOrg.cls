public class ConsumefromAkashOrg {

    public static void getData(){
        
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setMethod('GET');
        req.setEndpoint('callout:namedCredAKOrg/services/apexrest/DataAvailable');
        HttpResponse res= new HttpResponse();
        res=http.send(req);
        
        System.debug(res.getBody());
    }
}