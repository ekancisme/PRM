import os
import urllib.request
import re
from html.parser import HTMLParser

# Ensure directory exists
os.makedirs("stitch_assets", exist_ok=True)

screens = {
    "1_profile": {
        "html": "https://contribution.usercontent.google.com/download?c=CgthaWRhX2NvZGVmeBJ6Eh1hcHBfY29tcGFuaW9uX2dlbmVyYXRlZF9maWxlcxpZCiVodG1sX2UxNzcxMWVhYTBjNjQwYjViZmNjOWRlNzViZTlkMTBkEgsSBxDNjYLnlBoYAZIBIgoKcHJvamVjdF9pZBIUQhIzMzgzMjI4MTY0ODkxOTg1MjU&filename=&opi=89354086",
        "image": "https://lh3.googleusercontent.com/aida/AP1WRLumuO0i-SuC6lI5BjurBu09LaR_Fojtjr44EoX5I1nyl8P0U9Im_986odL_It1VXuzK1ENK0jnT1W_9gkgo2Wy1J5E0SdEsfNi3g3pPfkOCLcSANBn87jc1hKzf-woSIocW0IVWKPx9d0DI89r_qN3haWh6sjWm2cAOKkvWonMPbnwlvk7-essHSgleZr6BIwe-85LIJGdNIeb0fc2PnXDamYK2JU5E1EAX22ZASh9szZvvAME60LS7VA"
    },
    "2_schedule": {
        "html": "https://contribution.usercontent.google.com/download?c=CgthaWRhX2NvZGVmeBJ6Eh1hcHBfY29tcGFuaW9uX2dlbmVyYXRlZF9maWxlcxpZCiVodG1sXzM0Nzk2ZWVhN2QyMjRmMDc4MDYzZTM4ZTQ5YTM2ZWFhEgsSBxDNjYLnlBoYAZIBIgoKcHJvamVjdF9pZBIUQhIzMzgzMjI4MTY0ODkxOTg1MjU&filename=&opi=89354086",
        "image": "https://lh3.googleusercontent.com/aida/AP1WRLsZ6xK2m563nNzZ_ebvvdbmptfpd5BOo5zHAaLs0YnYqN9AFo5wCcj2mKTlE8oUtEV7jZntguGN-MV_JPCn68BqbJpAukLte0u83Ssh8krVjVWyrmgJrGDnPXBlcIt8AB3v3jftDMCXE9VdklK8K9p8JSm6hO1at3o8tUV-sxxOswvPfg7Z_2_Xt-scTUNmc2XuyB7oaMGr4p_-LMyD55nofLt8hiqSzhhhWcTBVFX39JLh_vJPTSBI"
    },
    "3_progress": {
        "html": "https://contribution.usercontent.google.com/download?c=CgthaWRhX2NvZGVmeBJ6Eh1hcHBfY29tcGFuaW9uX2dlbmVyYXRlZF9maWxlcxpZCiVodG1sX2Y1OTE1ZjNmOTk1MDQzZjBhMjFjMGYxNzEzYjdhZDljEgsSBxDNjYLnlBoYAZIBIgoKcHJvamVjdF9pZBIUQhIzMzgzMjI4MTY0ODkxOTg1MjU&filename=&opi=89354086",
        "image": "https://lh3.googleusercontent.com/aida/AP1WRLu5bxjQpuKiMcPz8a1bTULnrH4y6OQSeJYMe6q2OtYf2_V7uCnHg4a2EZWY_JzFwp5HXX9XXUSXuBMqFcIa8HI3gs567IPr_5rpBkgDk4KhqdtTohJfZuW90rIA69AOqiSm79JiBq0HZHyXN-_BQyWMsQ7_AIzQhCm7fHB6b9GT7B5FXI-6fUBSGdOmTxQlbNKkmgrKfSslz0HdTglxN1aQtoUrOnZkUpSwSqOPIJ62KL-pas2jOXpb"
    },
    "4_trainer": {
        "html": "https://contribution.usercontent.google.com/download?c=CgthaWRhX2NvZGVmeBJ6Eh1hcHBfY29tcGFuaW9uX2dlbmVyYXRlZF9maWxlcxpZCiVodG1sXzYwNjMxNWU2M2ZiOTRjNjNiZTAxNTZkMjRmNGNkZGRmEgsSBxDNjYLnlBoYAZIBIgoKcHJvamVjdF9pZBIUQhIzMzgzMjI4MTY0ODkxOTg1MjU&filename=&opi=89354086",
        "image": "https://lh3.googleusercontent.com/aida/AP1WRLvdN0-w3idyYLxDFcpU8qSOAB2ikSEUPpOvT38CfzFrbJmWJr3vLTDw5z4hHIqHBKS1zHQiJw9mvSGAEjOOiXj4_URZHXRfiUEp50oUMIFOLwCvGT4DgiN4NLAon5jADMtM9xvD6CUnRqFL0yISyN-jboyIYTeMwlu1ixryqdNz-jGBw0841OC5yzNqms3TI2NdUKVU2f0Cl3AzP1cNnWmDrplfmypJYOuYwyTzmwUjJfjfUo1XItAdIg"
    },
    "5_packages": {
        "html": "https://contribution.usercontent.google.com/download?c=CgthaWRhX2NvZGVmeBJ6Eh1hcHBfY29tcGFuaW9uX2dlbmVyYXRlZF9maWxlcxpZCiVodG1sXzlmNDk5NjdjY2I3MjRjY2Y4N2JiOWJiOTIyY2M1N2ZiEgsSBxDNjYLnlBoYAZIBIgoKcHJvamVjdF9pZBIUQhIzMzgzMjI4MTY0ODkxOTg1MjU&filename=&opi=89354086",
        "image": "https://lh3.googleusercontent.com/aida/AP1WRLtYK5oWr8Sp2PO_S6Xm5BW_VZwuXKWBFMu_vksD-7ryWhYk85HPr5-RlvmlAB5ggi8f9VoMR_T0yeOdgUEGXOh1P2bk_6AVSRWB9lCHRzax-U2-ps_p2OTCc6KbX7prxEjtrxz8WQFyQ8RFpR-9FGFQ87YSf_ODbwZziskklFWgZBMcT_yMKjVi9BqUYXAhXfhbqzfHMj_vR2eQ4Y9S7PjEzENHmYxm395Nc6m43VHCxYYoLqS7scAotA"
    },
    "6_home": {
        "html": "https://contribution.usercontent.google.com/download?c=CgthaWRhX2NvZGVmeBJ6Eh1hcHBfY29tcGFuaW9uX2dlbmVyYXRlZF9maWxlcxpZCiVodG1sX2M0ZGRkMTBmMGNmYjQwMTNhMjUwMDRmNDU0YjE3NTQ4EgsSBxDNjYLnlBoYAZIBIgoKcHJvamVjdF9pZBIUQhIzMzgzMjI4MTY0ODkxOTg1MjU&filename=&opi=89354086",
        "image": "https://lh3.googleusercontent.com/aida/AP1WRLsr-nA-FpFa5vLDdviSWzA98_1IR0F-YFTCVJXFPl2Eh45BO4OraySzGGAtDuHy8mq_Fe0eYVLkcsrz64I24Qyl0ei6l8N9_7HXcrHZ1d2eHud5LjA74NZ-AwMRA5e7VFXaZarOiG2ccayMW1Lnz5FTl5K268OFWJQb1pzS7UAL9mfsa96tm8vS94cT8LE2GMGk3rk__1DVddNbXaf7sYSEFXkqYRKdxRiVbCpyGmH966X3N5OQJGzN"
    },
    "7_forgot_password": {
        "html": "https://contribution.usercontent.google.com/download?c=CgthaWRhX2NvZGVmeBJ6Eh1hcHBfY29tcGFuaW9uX2dlbmVyYXRlZF9maWxlcxpZCiVodG1sX2VjNDhmMGQyMTdiYTQ5YTVhZWNhMzdjMzhlYmQ2OGRkEgsSBxDNjYLnlBoYAZIBIgoKcHJvamVjdF9pZBIUQhIzMzgzMjI4MTY0ODkxOTg1MjU&filename=&opi=89354086",
        "image": "https://lh3.googleusercontent.com/aida/AP1WRLsFmWDJtZQf0pp0iWvfWQ1d9MKiCzuvLCChYoWp9YOjCKvoPdaqLI4w-LIg3WEdUhQtfSHx-67G-EP1uTPShQ4WOj-uNYgxtrC4dVk9goynNY5_3G2RehxQVVofWNIBz4mS6K96Kfy3-f-YxahnHq2jB00C93QAMtcY8vFZa5Rdn-227kXudFCQ5q-KKWl6Mbdc9JK39VonyyIEomQBVpctjoqpdArQaEeWSy3ZI8lG1pk2ID2F3bVBJA"
    },
    "8_splash": {
        "html": "https://contribution.usercontent.google.com/download?c=CgthaWRhX2NvZGVmeBJ6Eh1hcHBfY29tcGFuaW9uX2dlbmVyYXRlZF9maWxlcxpZCiVodG1sXzk1NmVkODJlOGE5MDQwYmI5MTgyMjQ1OWI0ZjQzOTkzEgsSBxDNjYLnlBoYAZIBIgoKcHJvamVjdF9pZBIUQhIzMzgzMjI4MTY0ODkxOTg1MjU&filename=&opi=89354086",
        "image": "https://lh3.googleusercontent.com/aida/AP1WRLBeFCjhfDcG5CaqlP_HTkdD__wtykQJekpL3ckYaqr78dzRL81KEiVyJGieEFYJacAzYf2vd4yTwVlCiL2OVZTa9Xn2qeYvehjqiQRA_B9Y3PhpYkCW7M39aKqDGIXCwE58IkAF4p3fjJZq22Z7ieg107yo50aq92lBGc-Af14PDPhEx-_cSrDoaxVQ_ulL53M84R8WR-x54U7CzAFWyNg9548UCbyhSqeAI5VfemnEbBADJLH3b3tiA"
    },
    "9_register": {
        "html": "https://contribution.usercontent.google.com/download?c=CgthaWRhX2NvZGVmeBJ6Eh1hcHBfY29tcGFuaW9uX2dlbmVyYXRlZF9maWxlcxpZCiVodG1sXzBiNTM0M2Y3MTEwZDQxYmI5ZTM0ZDg3ZmM0MjM4OGM5EgsSBxDNjYLnlBoYAZIBIgoKcHJvamVjdF9pZBIUQhIzMzgzMjI4MTY0ODkxOTg1MjU&filename=&opi=89354086",
        "image": "https://lh3.googleusercontent.com/aida/AP1WRLtxVcCjSG-VWMQY1nbg2ep25G7nTTvaCg2h_MDMXIIrW2Q9y0RV3dLo6MV0rwQQTkpd0NsyL09yeAItxXa4Zz4as15OCC5YPLJbjaONiW3FUnUsWDsRswFxKKvrRlg7zMGx2rXXe4aNSY62TFf7HA9abPAlM0zXpGO1buw-XZ7Ys-tuTvNmf65S2TIrCc4dfnEtcY8v4fji00nVscseoKLQg3OPvjhzTqIShuWOojpqHhuG4SY46469Ww"
    },
    "10_login": {
        "html": "https://contribution.usercontent.google.com/download?c=CgthaWRhX2NvZGVmeBJ6Eh1hcHBfY29tcGFuaW9uX2dlbmVyYXRlZF9maWxlcxpZCiVodG1sX2FhYjFjMjJkN2FkMjRiM2NiMDFkNjI4MTJmMTJlNWRiEgsSBxDNjYLnlBoYAZIBIgoKcHJvamVjdF9pZBIUQhIzMzgzMjI4MTY0ODkxOTg1MjU&filename=&opi=89354086",
        "image": "https://lh3.googleusercontent.com/aida/AP1WRLsVzienbk8OFWFv83bWeDUHEm-6N8LPtDZEDAQaGnusqnL9FJONM9Zz_nioJKxG4i4n9eYwYaxkzcOWpJ7dY5M7bFXxvCxM4Uw957fPjR1StIj8eHFnjO6GnVFDmH0wenVD0HzgPu8ABcdlM8Vuxxk-hVZ-rUZPtTjXdqM_ngxM6kqFnZCh5Odx7NyNuqvoSZ1CMzyCaYTPZJKJ75Y1YtOwKJzDvqZL4uohspfrHdu_kfQvJkDi62dHLw"
    }
}

class MyHTMLParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.text = []
        
    def handle_data(self, data):
        cleaned = data.strip()
        if cleaned:
            self.text.append(cleaned)

for name, urls in screens.items():
    print(f"Downloading {name}...")
    html_path = os.path.join("stitch_assets", f"{name}.html")
    img_path = os.path.join("stitch_assets", f"{name}.png")
    txt_path = os.path.join("stitch_assets", f"{name}_text.txt")
    
    # Download HTML
    try:
        urllib.request.urlretrieve(urls["html"], html_path)
    except Exception as e:
        print(f"Error downloading HTML for {name}: {e}")
        
    # Download Image
    try:
        urllib.request.urlretrieve(urls["image"], img_path)
    except Exception as e:
        print(f"Error downloading Image for {name}: {e}")
        
    # Parse text from HTML
    if os.path.exists(html_path):
        with open(html_path, "r", encoding="utf-8") as f:
            content = f.read()
            parser = MyHTMLParser()
            parser.feed(content)
            
            with open(txt_path, "w", encoding="utf-8") as out:
                out.write("\n".join(parser.text))
                
print("Done downloading and parsing screens.")
