string=input("Enter String")
dict={}
for i in string:
    if i in dict:
        dict[i]+=1
    else:
        dict[i]=1
res=""
for keys in dict.keys():
    res=res+keys
print(res)

